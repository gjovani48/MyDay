import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/clock.dart';
import '../../../core/utils/ids.dart';
import '../../entries/application/default_style.dart';
import '../../entries/application/entries_providers.dart';
import '../../entries/data/blocks.dart';
import '../../entries/data/entry.dart';
import '../../entries/data/entry_repository.dart';
import '../../entries/data/entry_style.dart';
import '../../entries/data/photo_repository.dart';
import '../../settings/application/settings_providers.dart';
import '../../templates/application/template_providers.dart';
import '../data/photo_picker.dart';

/// Which entry the editor has open. Equal by [id] so the provider stays the
/// same while the screen is open.
class EditorArgs {
  const EditorArgs({required this.id, this.newEntryDate, this.templateId});

  final String id;

  /// The day for a new entry, if [id] isn't in the database yet.
  final DateTime? newEntryDate;

  /// The template for a new entry; null starts a blank page.
  final String? templateId;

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
final autosaveDelayProvider = Provider<Duration>((ref) => const Duration(milliseconds: 500));

final editorControllerProvider = AsyncNotifierProvider.autoDispose
    .family<EditorController, EditorState, EditorArgs>(EditorController.new);

/// Holds the page being edited and saves it automatically: every change
/// restarts a short timer, and when it fires the page is written to the
/// local database. There is no Save button.
class EditorController extends AsyncNotifier<EditorState> {
  EditorController(this.args);

  final EditorArgs args;

  late EntryRepository _repository;
  late PhotoRepository _photos;
  late DateTime Function() _now;
  Timer? _timer;

  /// Whether the entry has a row in the database.
  bool _persisted = false;

  /// Deleted with [delete]: its photos are kept for Undo.
  bool _deleted = false;

  /// What a new page looked like before the user touched it, so a template
  /// page with nothing written on it isn't saved.
  String? _untouched;

  /// The newest version not yet written, or null when everything is saved.
  Entry? _unsaved;

  @override
  Future<EditorState> build() async {
    _repository = ref.watch(entryRepositoryProvider);
    _photos = ref.watch(photoRepositoryProvider);
    _now = ref.watch(clockProvider);
    ref.onDispose(_onDispose);

    final existing = await _repository.getEntry(args.id);
    if (existing != null && existing.deletedAt == null) {
      _persisted = true;
      return EditorState(entry: existing, status: SaveStatus.saved);
    }
    final date = args.newEntryDate ?? _now();
    final template = args.templateId == null
        ? null
        : (await ref.read(templatesProvider.future))
              .where((t) => t.id == args.templateId)
              .firstOrNull;
    final entry =
        template?.createEntry(id: args.id, date: date, now: _now()) ??
        Entry.blank(
          id: args.id,
          date: date,
          now: _now(),
        ).copyWith(style: await readDefaultStyle(ref.read(settingsRepositoryProvider)));
    _untouched = _contentOf(entry);
    return EditorState(entry: entry, status: SaveStatus.idle);
  }

  static String _contentOf(Entry e) =>
      jsonEncode([e.title, e.mood, e.coverPhotoId, for (final b in e.blocks) b.toJson()]);

  /// True when there's nothing worth keeping on the page.
  bool _isBlank(Entry entry) => entry.isEmpty || _contentOf(entry) == _untouched;

  Entry? get _entry => state.value?.entry;

  void setTitle(String title) => _change((e) => e.copyWith(title: title));

  void setMood(int? mood) => _change((e) => e.copyWith(mood: () => mood));

  void setDate(DateTime date) => _change((e) => e.copyWith(entryDate: date));

  void setStyle(EntryStyle style) => _change((e) => e.copyWith(style: style));

  void removeCover() => _change((e) => e.copyWith(coverPhotoId: () => null));

  /// Uses the cropped photo as the cover. The original is kept so the cover
  /// can be repositioned later.
  Future<void> setCover({required String croppedPath, required String originalPath}) async {
    final id = await _photos.add(
      entryId: args.id,
      sourcePath: croppedPath,
      originalPath: originalPath,
    );
    _change((e) => e.copyWith(coverPhotoId: () => id));
  }

  /// The uncropped cover photo, for repositioning.
  Future<String?> coverOriginalPath() async {
    final id = _entry?.coverPhotoId;
    return id == null ? null : (await _photos.originalOf(id))?.path;
  }

  Future<void> setBackgroundPhoto(String path) async {
    final id = await _photos.add(entryId: args.id, sourcePath: path);
    _change((e) => e.copyWith(style: e.style.withBackground(PageBackground.photo(id))));
  }

  /// Puts a photo into a photo box: an empty one, or in place of its photo
  /// (a new crop, or a different photo).
  Future<void> fillPhoto(String blockId, PickedPhoto photo) async {
    final id = await _addPhoto(photo);
    _change(
      (e) => e.copyWith(
        blocks: [
          for (final b in e.blocks)
            b is PhotoBlock && b.id == blockId ? b.copyWith(photoId: id) : b,
        ],
      ),
    );
  }

  /// Adds photos after the block with id [afterId], or at the end. There's
  /// always a paragraph after them so the user can keep writing.
  Future<void> addPhotos(List<PickedPhoto> picked, {String? afterId}) async {
    final photos = [
      for (final photo in picked) PhotoBlock(id: newId(), photoId: await _addPhoto(photo)),
    ];
    if (photos.isEmpty) return;
    _change((e) {
      final blocks = [...e.blocks];
      final index = blocks.indexWhere((b) => b.id == afterId);
      final at = index == -1 ? blocks.length : index + 1;
      blocks.insertAll(at, photos);
      if (blocks.last is PhotoBlock) blocks.add(ParagraphBlock.empty());
      return e.copyWith(blocks: blocks);
    });
  }

  /// The uncropped photo behind [photoId], to crop again; null if its file
  /// is gone (for example after the app was reinstalled).
  Future<String?> uncroppedPhotoPath(String photoId) async =>
      (await _photos.uncroppedOf(photoId))?.path;

  Future<String> _addPhoto(PickedPhoto photo) => _photos.add(
    entryId: args.id,
    sourcePath: photo.path,
    originalPath: photo.original == photo.path ? null : photo.original,
  );

  /// Replaces the block with the same id.
  void updateBlock(Block block) =>
      _change((e) => e.copyWith(blocks: [for (final b in e.blocks) b.id == block.id ? block : b]));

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
    // A photo can finish copying after the editor has closed.
    if (!ref.mounted) return;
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
    if (!_persisted && _isBlank(entry)) {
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
      if (entry != null && _persisted && _isBlank(entry)) {
        await _repository.deleteEntry(entry.id);
        _persisted = false;
      }
      // Clear out replaced and removed photos, unless the save failed (the
      // version in the database may still need them) or the page was
      // deleted (Undo brings it back with its photos; they go when the page
      // is purged after 30 days).
      if (entry != null && _unsaved == null && !_deleted) {
        await _photos.deleteUnused(entry.id, _persisted ? entry.photoIds : const {});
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
      _deleted = true;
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
    if (_persisted || !_isBlank(entry)) {
      unawaited(_repository.saveEntry(entry));
    }
  }
}
