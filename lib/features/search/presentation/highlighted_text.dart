import 'package:material_ui/material_ui.dart';

/// Shows [text] with every occurrence of [words] highlighted (case ignored).
class HighlightedText extends StatelessWidget {
  const HighlightedText({
    super.key,
    required this.text,
    required this.words,
    required this.style,
    required this.highlightColor,
    this.maxLines,
  });

  final String text;
  final List<String> words;
  final TextStyle style;
  final Color highlightColor;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          for (final (part, isMatch) in splitMatches(text, words))
            TextSpan(
              text: part,
              style: isMatch
                  ? TextStyle(backgroundColor: highlightColor, fontWeight: FontWeight.w600)
                  : null,
            ),
        ],
      ),
      style: style,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
    );
  }
}

/// Splits [text] into pieces, marking which ones match any of [words].
List<(String, bool)> splitMatches(String text, List<String> words) {
  final cleaned = words.where((w) => w.isNotEmpty).map(RegExp.escape).toList();
  if (cleaned.isEmpty || text.isEmpty) return [(text, false)];
  final pattern = RegExp(cleaned.join('|'), caseSensitive: false);
  final parts = <(String, bool)>[];
  var last = 0;
  for (final m in pattern.allMatches(text)) {
    if (m.start > last) parts.add((text.substring(last, m.start), false));
    parts.add((m.group(0)!, true));
    last = m.end;
  }
  if (last < text.length) parts.add((text.substring(last), false));
  return parts;
}

/// A short piece of [text] around the first match of [word], so the match is
/// visible in a two-line preview.
String snippetAround(String text, String word, {int before = 40}) {
  final index = text.toLowerCase().indexOf(word.toLowerCase());
  if (index <= before) return text;
  var start = index - before;
  // Start at a word boundary.
  final space = text.indexOf(' ', start);
  if (space != -1 && space < index) start = space + 1;
  return '…${text.substring(start)}';
}
