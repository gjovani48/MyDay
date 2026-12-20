import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/clock.dart';
import '../../entries/application/entries_providers.dart';
import '../../entries/data/blocks.dart';
import '../../entries/data/entry.dart';
import '../../entries/data/entry_repository.dart';

/// Which entry the editor has open. Equal by [id] so the provider stays the
/// same while the screen is open.
class EditorArgs {
  const EditorArgs({required this.id, this.newEntryDate});

  final String id;

  /// The day for a new entry, if [id] isn't in the database yet.
  final DateTime? newEntryDate;

  @override
  bool operator ==(Object other) => other is EditorArgs && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

enum SaveStatus {
  /// Nothing to save yet (a new page the user hasn't touched).
  idle,

  /// Changes waiting for the autosave timer.
  pending,
  saving,
  saved,
  failed,
}

class EditorState {
  const EditorState({required this.entry, required this.status});

  final Entry entry;
  final SaveStatus status;

  EditorState copyWith({Entry? entry, SaveStatus? status}) =>
      EditorState(entry: entry ?? this.entry, status: status ?? this.status);
}

/// How long the editor waits after the last change before saving. Short
/// enough that a page is saved within 1 s of the last keystroke.
final autosaveDelayProvider = Provider<Duration>(
  (ref) => const Duration(milliseconds: 500),
);

final editorControllerProvider = AsyncNotifierProvider.autoDispose
    .family<EditorController, EditorState, EditorArgs>(EditorController.new);

/// Holds the page being edited and saves it automatically: every change
/// restarts a short timer, and when it fires the page is written to the
/// local database. There is no Save button.
class EditorController extends AsyncNotifier<EditorState> {
  EditorController(this.args);

  final EditorArgs args;

  late EntryRepository _repository;
  late DateTime Function() _now;
  Timer? _timer;

  /// Whether the entry has a row in the database.
  bool _persisted = false;

  /// The newest version not yet written, or null when everything is saved.
  Entry? _unsaved;

  @override
  Future<EditorState> build() async {
    _repository = ref.watch(entryRepositoryProvider);
    _now = ref.watch(clockProvider);
    ref.onDispose(_onDispose);

    final existing = await _repository.getEntry(args.id);
    if (existing != null && existing.deletedAt == null) {
      _persisted = true;
      return EditorState(entry: existing, status: SaveStatus.saved);
    }
    final blank = Entry.blank(
      id: args.id,
      date: args.newEntryDate ?? _now(),
      now: _now(),
    );
    return EditorState(entry: blank, status: SaveStatus.idle);
  }

  Entry? get _entry => state.value?.entry;

  void setTitle(String title) => _change((e) => e.copyWith(title: title));

  void setMood(int? mood) => _change((e) => e.copyWith(mood: () => mood));

  void setDate(DateTime date) => _change((e) => e.copyWith(entryDate: date));

  /// Replaces the block with the same id.
  void updateBlock(Block block) => _change(
    (e) => e.copyWith(
      blocks: [for (final b in e.blocks) b.id == block.id ? block : b],
    ),
  );

  /// Adds [block] after the block with id [afterId], or at the end.
  void insertBlock(Block block, {String? afterId}) => _change((e) {
    final blocks = [...e.blocks];
    final index = afterId == null ? -1 : blocks.indexWhere((b) => b.id == afterId);
    blocks.insert(index == -1 ? blocks.length : index + 1, block);
    return e.copyWith(blocks: blocks);
  });

  /// Removes a block. The page always keeps at least one paragraph to type in.
  void removeBlock(String id) => _change((e) {
    final blocks = e.blocks.where((b) => b.id != id).toList();
    if (blocks.isEmpty) blocks.add(ParagraphBlock.empty());
    return e.copyWith(blocks: blocks);
  });

  /// Moves a block up (-1) or down (+1).
  void moveBlock(String id, int direction) => _change((e) {
    final blocks = [...e.blocks];
    final from = blocks.indexWhere((b) => b.id == id);
    final to = from + direction;
    if (from == -1 || to < 0 || to >= blocks.length) return e;
    blocks.insert(to, blocks.removeAt(from));
    return e.copyWith(blocks: blocks);
  });

  void _change(Entry Function(Entry) update) {
    final current = _entry;
    if (current == null) return;
    final next = update(current).copyWith(updatedAt: _now());
    _unsaved = next;
    state = AsyncData(EditorState(entry: next, status: SaveStatus.pending));
    _timer?.cancel();
    _timer = Timer(ref.read(autosaveDelayProvider), save);
  }

  /// Writes the newest changes now. Called by the autosave timer, and by the
  /// screen when the user leaves or the app goes to the background.
  Future<void> save() async {
    _timer?.cancel();
    final entry = _unsaved;
    if (entry == null) return;
    // A brand-new page stays out of the database until it has content.
    if (!_persisted && entry.isEmpty) {
      _unsaved = null;
      _setStatus(entry, SaveStatus.idle);
      return;
    }
    _setStatus(entry, SaveStatus.saving);
    try {
      await _repository.saveEntry(entry);
      _persisted = true;
      // Only clear if nothing changed while we were writing.
      if (identical(_unsaved, entry)) {
        _unsaved = null;
        _setStatus(entry, SaveStatus.saved);
      }
    } catch (_) {
      // Keep _unsaved so the next change or leaving the page retries.
      // Page text is never logged.
      _setStatus(entry, SaveStatus.failed);
    }
  }

  /// Saves, then removes the page if the user left it empty.
  Future<void> close() async {
    // The screen may already be gone; stay alive until the write finishes.
    final link = ref.keepAlive();
    try {
      await save();
      final entry = _entry;
      if (entry != null && _persisted && entry.isEmpty) {
        await _repository.deleteEntry(entry.id);
        _persisted = false;
      }
    } finally {
      link.close();
    }
  }

  /// Deletes the page (it becomes a tombstone for sync).
  Future<void> delete() async {
    _timer?.cancel();
    _unsaved = null;
    final entry = _entry;
    if (entry != null && _persisted) {
      await _repository.deleteEntry(entry.id);
      _persisted = false;
    }
  }

  void _setStatus(Entry entry, SaveStatus status) {
    if (!ref.mounted) return;
    // Don't overwrite newer typing with an older status.
    if (!identical(_entry, entry)) return;
    state = AsyncData(EditorState(entry: entry, status: status));
  }

  void _onDispose() {
    _timer?.cancel();
    final entry = _unsaved;
    if (entry == null) return;
    // The screen is gone; finish the write in the background so nothing is
    // lost. Drift completes it even though this provider is disposed.
    if (_persisted || !entry.isEmpty) {
      unawaited(_repository.saveEntry(entry));
    }
  }
}
