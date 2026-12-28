import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../app/theme/tokens.dart';
import '../../../app/widgets/journal_paper.dart';
import '../../../core/utils/clock.dart';
import '../../../l10n/l10n.dart';
import '../../entries/application/entries_providers.dart';
import '../../entries/data/entry.dart';
import '../../entries/data/entry_repository.dart';
import '../../entries/presentation/entry_card.dart';
import '../../entries/presentation/mood.dart';
import 'highlighted_text.dart';

/// Search pages by word, with mood and month filters.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _textController = TextEditingController();
  EntrySearch _search = const EntrySearch();

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _update({String? text, int? Function()? mood, DateTime? Function()? month}) {
    setState(() {
      _search = EntrySearch(
        text: text ?? _search.text,
        mood: mood != null ? mood() : _search.mood,
        month: month != null ? month() : _search.month,
      );
    });
  }

  Future<void> _pickMonth() async {
    final now = ref.read(clockProvider)();
    final locale = Localizations.localeOf(context).toString();
    // The last 24 months, newest first.
    final months = [for (var i = 0; i < 24; i++) DateTime(now.year, now.month - i)];
    final picked = await showModalBottomSheet<DateTime?>(
      context: context,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              title: Text(context.l10n.anyMonth),
              onTap: () => Navigator.pop(context, DateTime(0)),
            ),
            for (final m in months)
              ListTile(
                title: Text(DateFormat.yMMMM(locale).format(m)),
                selected: _search.month?.year == m.year && _search.month?.month == m.month,
                onTap: () => Navigator.pop(context, m),
              ),
          ],
        ),
      ),
    );
    if (picked == null) return;
    _update(month: () => picked.year == 0 ? null : picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final results = ref.watch(searchResultsProvider(_search));
    final words = _search.text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();

    return Scaffold(
      body: DotGridPaper(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(Space.screen, Space.sm, Space.screen, Space.sm),
                child: Row(
                  spacing: Space.sm,
                  children: [
                    CircleButton(
                      icon: Icons.chevron_left_rounded,
                      tooltip: l10n.back,
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                    Expanded(
                      child: TextField(
                        autofocus: true,
                        controller: _textController,
                        onChanged: (t) => _update(text: t),
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: l10n.searchHint,
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: _search.text.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: l10n.clearSearch,
                                  icon: const Icon(Icons.close_rounded),
                                  onPressed: () {
                                    _textController.clear();
                                    _update(text: '');
                                  },
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: kTouchTarget,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: Space.screen),
                  children: [
                    FilterChip(
                      label: Text(
                        _search.month == null
                            ? l10n.anyMonth
                            : DateFormat.yMMM(locale).format(_search.month!),
                      ),
                      selected: _search.month != null,
                      onSelected: (_) => _pickMonth(),
                    ),
                    const SizedBox(width: Space.sm),
                    for (final mood in moodValues) ...[
                      FilterChip(
                        label: Text(moodLabel(context, mood)),
                        selected: _search.mood == mood,
                        onSelected: (on) => _update(mood: () => on ? mood : null),
                      ),
                      const SizedBox(width: Space.sm),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: Space.sm),
              Expanded(
                child: _search.isEmpty
                    ? _Message(l10n.searchPrompt)
                    : results.when(
                        data: (list) => list.isEmpty
                            ? _Message(l10n.searchNoResults)
                            : ListView.separated(
                                padding: const EdgeInsets.fromLTRB(
                                  Space.screen,
                                  Space.sm,
                                  Space.screen,
                                  Space.xxl,
                                ),
                                itemCount: list.length,
                                separatorBuilder: (_, _) => const SizedBox(height: Space.md),
                                itemBuilder: (context, i) => EntryCard(
                                  entry: list[i],
                                  onTap: () => openEntry(context, list[i].id),
                                  preview: _preview(context, list[i], words),
                                ),
                              ),
                        loading: () => const SizedBox.shrink(),
                        error: (_, _) => _Message(l10n.loadError),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget? _preview(BuildContext context, Entry entry, List<String> words) {
    if (words.isEmpty) return null;
    return HighlightedText(
      text: snippetAround(entry.bodyText.replaceAll('\n', ' '), words.first),
      words: words,
      style: context.text.bodySmall!,
      highlightColor: context.colors.honey.withValues(alpha: 0.45),
      maxLines: 2,
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  // Aligned so the text takes only the room it needs, not the whole area
  // below the filters (screen readers outline it).
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: Padding(
      padding: const EdgeInsets.all(Space.xxl),
      child: Text(text, style: context.text.bodySmall, textAlign: TextAlign.center),
    ),
  );
}
