import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../glossary/glossary_entry_sheet.dart';

/// Renders lesson body text, turning `[[Display::glossaryKey]]` markup
/// into tappable links that open that glossary entry (see
/// `skill_nodes_content.dart` for why only the first mention of a term is
/// marked up this way).
class LessonText extends StatelessWidget {
  const LessonText(this.source, {super.key, this.style});

  final String source;
  final TextStyle? style;

  static final _markupPattern = RegExp(r'\[\[(.*?)::(.*?)\]\]');

  @override
  Widget build(BuildContext context) {
    final baseStyle = style ?? Theme.of(context).textTheme.bodyLarge;
    final linkStyle = baseStyle?.copyWith(
      color: Theme.of(context).colorScheme.primary,
      fontWeight: FontWeight.w600,
      decoration: TextDecoration.underline,
    );

    final spans = <InlineSpan>[];
    var lastEnd = 0;
    for (final match in _markupPattern.allMatches(source)) {
      if (match.start > lastEnd) {
        spans.add(TextSpan(text: source.substring(lastEnd, match.start)));
      }
      final display = match.group(1)!;
      final key = match.group(2)!;
      spans.add(
        TextSpan(
          text: display,
          style: linkStyle,
          recognizer: TapGestureRecognizer()
            ..onTap = () => showGlossaryEntry(context, key),
        ),
      );
      lastEnd = match.end;
    }
    if (lastEnd < source.length) {
      spans.add(TextSpan(text: source.substring(lastEnd)));
    }

    return Text.rich(TextSpan(style: baseStyle, children: spans));
  }
}
