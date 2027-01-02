import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/brand.dart';

/// Renders the small markdown subset used by study notes
/// (content/PROMPT.md): `##`/`###` headings, `-` bullets (2-space nesting),
/// `1.` lists, `**bold**`, `*italic*`, paragraphs. Each `##` section becomes
/// a coloured card.
class NotesMarkdown extends StatelessWidget {
  const NotesMarkdown(this.source, {super.key});
  final String source;

  static IconData _iconFor(String heading, int i) {
    final h = heading.toLowerCase();
    bool has(List<String> w) => w.any(h.contains);
    if (has(['key', 'ମୁଖ୍ୟ', 'idea'])) return Icons.lightbulb_rounded;
    if (has(['formula', 'fact', 'ସୂତ୍ର', 'ତଥ୍ୟ'])) {
      return Icons.functions_rounded;
    }
    if (has(['example', 'ଉଦାହରଣ'])) return Icons.edit_note_rounded;
    if (has(['tip', 'memory', 'କୌଶଳ', 'ମନେ'])) {
      return Icons.auto_awesome_rounded;
    }
    if (has(['mistake', 'ଭୁଲ'])) return Icons.report_rounded;
    return const [
      Icons.bookmark_rounded,
      Icons.star_rounded,
      Icons.flag_rounded,
    ][i % 3];
  }

  static int _tintFor(String heading, int i) {
    final h = heading.toLowerCase();
    if (h.contains('mistake') || h.contains('ଭୁଲ')) return 3;
    return i % 5 == 3 ? 4 : i % 5;
  }

  @override
  Widget build(BuildContext context) {
    final sections = <(String?, List<String>)>[];
    for (final line in source.replaceAll('\r', '').split('\n')) {
      if (line.startsWith('## ')) {
        sections.add((line.substring(3).trim(), []));
      } else {
        if (sections.isEmpty) sections.add((null, []));
        sections.last.$2.add(line);
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, (title, lines)) in sections.indexed)
          if (title != null || lines.any((l) => l.trim().isNotEmpty))
            _Section(
              title: title,
              icon: _iconFor(title ?? '', i),
              tint: _tintFor(title ?? '', i),
              lines: lines,
            ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.icon,
    required this.tint,
    required this.lines,
  });
  final String? title;
  final IconData icon;
  final int tint;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final (_, strong) = Brand.tiles[tint % Brand.tiles.length];
    final fg = Brand.tileInk(context, tint);
    final blocks = <Widget>[];
    final para = <String>[];
    void flush() {
      if (para.isEmpty) return;
      blocks.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text.rich(inlineSpans(para.join(' '))),
        ),
      );
      para.clear();
    }

    for (final raw in lines) {
      final indent = raw.length - raw.trimLeft().length;
      final line = raw.trim();
      final num = RegExp(r'^(\d+)\.\s+(.*)$').firstMatch(line);
      if (line.isEmpty) {
        flush();
      } else if (line.startsWith('### ')) {
        flush();
        blocks.add(
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 6),
            child: Text(
              line.substring(4),
              style: TextStyle(fontWeight: FontWeight.w800, color: fg),
            ),
          ),
        );
      } else if (line.startsWith('- ') || line.startsWith('* ')) {
        flush();
        blocks.add(
          _Bullet(
            marker: Icon(Icons.circle, size: 7, color: fg),
            indent: indent >= 2 ? 18 : 0,
            child: Text.rich(inlineSpans(line.substring(2))),
          ),
        );
      } else if (num != null) {
        flush();
        blocks.add(
          _Bullet(
            marker: CircleAvatar(
              radius: 10,
              backgroundColor: strong,
              child: Text(
                num.group(1)!,
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            indent: indent >= 2 ? 18 : 0,
            child: Text.rich(inlineSpans(num.group(2)!)),
          ),
        );
      } else {
        para.add(line);
      }
    }
    flush();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
        child: DefaultTextStyle.merge(
          style: const TextStyle(fontSize: 15.5, height: 1.5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title != null) ...[
                Row(
                  children: [
                    TintIcon(icon, tint: tint, size: 34),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        title!,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: fg,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
              ],
              ...blocks,
            ],
          ),
        ),
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet({required this.marker, required this.child, this.indent = 0});
  final Widget marker;
  final Widget child;
  final double indent;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(left: indent, bottom: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 26,
          child: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Align(alignment: Alignment.topLeft, child: marker),
          ),
        ),
        Expanded(child: child),
      ],
    ),
  );
}

/// `**bold**` and `*italic*` inside one line.
TextSpan inlineSpans(String text) {
  final spans = <InlineSpan>[];
  final re = RegExp(r'\*\*(.+?)\*\*|\*(.+?)\*');
  var at = 0;
  for (final m in re.allMatches(text)) {
    if (m.start > at) spans.add(TextSpan(text: text.substring(at, m.start)));
    spans.add(
      m.group(1) != null
          ? TextSpan(
              text: m.group(1),
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                backgroundColor: Brand.goldSoft,
                color: Brand.onGold,
              ),
            )
          : TextSpan(
              text: m.group(2),
              style: const TextStyle(fontStyle: FontStyle.italic),
            ),
    );
    at = m.end;
  }
  if (at < text.length) spans.add(TextSpan(text: text.substring(at)));
  return TextSpan(children: spans);
}
