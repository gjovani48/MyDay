import 'package:flutter_test/flutter_test.dart';
import 'package:myday/features/search/presentation/highlighted_text.dart';

void main() {
  test('splitMatches marks every match, ignoring case', () {
    expect(splitMatches('Sun and sunny', ['sun']), [
      ('Sun', true),
      (' and ', false),
      ('sun', true),
      ('ny', false),
    ]);
  });

  test('splitMatches treats regex characters as text', () {
    expect(splitMatches('a.b', ['.']), [
      ('a', false),
      ('.', true),
      ('b', false),
    ]);
  });

  test('snippetAround starts near the match at a word boundary', () {
    final text = '${'word ' * 20}target here';
    final snippet = snippetAround(text, 'target', before: 12);
    expect(snippet, startsWith('…'));
    expect(snippet, contains('target here'));
    expect(snippet.length, lessThan(text.length));
  });
}
