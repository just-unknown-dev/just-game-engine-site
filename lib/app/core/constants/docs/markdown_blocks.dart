/// The docs' Markdown subset (see `DocPage`), parsed into blocks. Pure
/// Dart: `MarkdownView` draws the blocks in Flutter, and the static page
/// builder writes them as HTML, so both agree on structure and heading ids.
library;

/// A block of a document.
sealed class MdBlock {
  const MdBlock();
}

/// A `##` or `###` heading, with its anchor id.
final class MdHeading extends MdBlock {
  const MdHeading(this.level, this.text, this.slug);
  final int level;
  final String text;
  final String slug;
}

final class MdParagraph extends MdBlock {
  const MdParagraph(this.text);
  final String text;
}

final class MdList extends MdBlock {
  const MdList(this.ordered, this.items);
  final bool ordered;
  final List<String> items;
}

/// Fenced code: its language and optional title (a file name).
final class MdCode extends MdBlock {
  const MdCode(this.language, this.title, this.code);
  final String language;
  final String? title;
  final String code;
}

/// A `>` callout: `note`, `tip` or `warning`. Paragraphs are separated by a
/// blank line.
final class MdCallout extends MdBlock {
  const MdCallout(this.kind, this.text);
  final String kind;
  final String text;
}

final class MdTable extends MdBlock {
  const MdTable(this.header, this.rows);
  final List<String> header;
  final List<List<String>> rows;
}

/// The inline subset: group 1 is `code`; groups 2–3 are **bold** and its
/// text; groups 4–6 are a [link](url), its label and its url.
final inlineToken = RegExp(
  r'(`[^`]+`)|(\*\*(.+?)\*\*)|(\[([^\]]+)\]\(([^)\s]+)\))',
);

final _bullet = RegExp(r'^\s{0,1}[-*] (.*)$');
final _numbered = RegExp(r'^\s{0,1}\d+\. (.*)$');
final _parseCache = <String, List<MdBlock>>{};

/// A URL-friendly id for a heading.
String slugify(String text) => text
    .toLowerCase()
    .replaceAll(RegExp(r'[`*\[\]()]'), '')
    .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
    .replaceAll(RegExp(r'^-+|-+$'), '');

/// The blocks of [source], cached.
List<MdBlock> parseMarkdown(String source) =>
    _parseCache.putIfAbsent(source, () => _parseUncached(source));

List<MdBlock> _parseUncached(String source) {
  final lines = source.replaceAll('\r\n', '\n').split('\n');
  final blocks = <MdBlock>[];
  final slugs = <String, int>{};
  var i = 0;

  bool startsBlock(String line) =>
      line.startsWith('```') ||
      line.startsWith('## ') ||
      line.startsWith('### ') ||
      line.startsWith('>') ||
      line.trimLeft().startsWith('|') ||
      _bullet.hasMatch(line) ||
      _numbered.hasMatch(line);

  while (i < lines.length) {
    final line = lines[i];
    final trimmed = line.trim();

    if (trimmed.isEmpty) {
      i++;
      continue;
    }

    // Fenced code.
    if (trimmed.startsWith('```')) {
      final info = trimmed.substring(3).trim();
      final space = info.indexOf(' ');
      final language = (space == -1 ? info : info.substring(0, space)).trim();
      final title = space == -1 ? null : info.substring(space + 1).trim();
      // Code under a list item is indented with it; drop that indent.
      final indent = RegExp('^ {0,${line.length - line.trimLeft().length}}');
      final code = <String>[];
      i++;
      while (i < lines.length && !lines[i].trim().startsWith('```')) {
        code.add(lines[i].replaceFirst(indent, ''));
        i++;
      }
      i++; // closing fence
      blocks.add(
        MdCode(
          language.isEmpty ? 'text' : language,
          title?.isEmpty ?? true ? null : title,
          code.join('\n'),
        ),
      );
      continue;
    }

    // Headings.
    if (line.startsWith('## ') || line.startsWith('### ')) {
      final level = line.startsWith('### ') ? 3 : 2;
      final text = line.substring(level + 1).trim();
      var slug = slugify(text);
      final seen = slugs[slug] ?? 0;
      slugs[slug] = seen + 1;
      if (seen > 0) slug = '$slug-$seen';
      blocks.add(MdHeading(level, text, slug));
      i++;
      continue;
    }

    // Callouts.
    if (trimmed.startsWith('>')) {
      final parts = <String>[];
      final current = <String>[];
      while (i < lines.length && lines[i].trim().startsWith('>')) {
        final content = lines[i].trim().substring(1).trim();
        if (content.isEmpty) {
          if (current.isNotEmpty) parts.add(current.join(' '));
          current.clear();
        } else {
          current.add(content);
        }
        i++;
      }
      if (current.isNotEmpty) parts.add(current.join(' '));
      final text = parts.join('\n\n');
      final lower = text.toLowerCase();
      final kind = lower.startsWith('**warning')
          ? 'warning'
          : lower.startsWith('**tip')
          ? 'tip'
          : 'note';
      blocks.add(MdCallout(kind, text));
      continue;
    }

    // Tables.
    if (trimmed.startsWith('|')) {
      final rows = <List<String>>[];
      while (i < lines.length && lines[i].trim().startsWith('|')) {
        final cells = _splitRow(lines[i].trim());
        final isSeparator = cells.every(
          (c) => RegExp(r'^:?-{2,}:?$').hasMatch(c.trim()),
        );
        if (!isSeparator) rows.add(cells);
        i++;
      }
      if (rows.isNotEmpty) {
        blocks.add(MdTable(rows.first, rows.skip(1).toList()));
      }
      continue;
    }

    // Lists.
    final bulletMatch = _bullet.firstMatch(line);
    final numberMatch = bulletMatch == null ? _numbered.firstMatch(line) : null;
    if (bulletMatch != null || numberMatch != null) {
      final ordered = numberMatch != null;
      final pattern = ordered ? _numbered : _bullet;
      final items = <String>[];
      while (i < lines.length) {
        final l = lines[i];
        final m = pattern.firstMatch(l);
        if (m != null) {
          items.add(m.group(1)!.trim());
          i++;
        } else if (l.startsWith('  ') &&
            l.trim().isNotEmpty &&
            items.isNotEmpty) {
          items[items.length - 1] = '${items.last} ${l.trim()}';
          i++;
        } else {
          break;
        }
      }
      blocks.add(MdList(ordered, items));
      continue;
    }

    // Paragraph.
    final para = <String>[];
    while (i < lines.length &&
        lines[i].trim().isNotEmpty &&
        (para.isEmpty || !startsBlock(lines[i]))) {
      para.add(lines[i].trim());
      i++;
    }
    blocks.add(MdParagraph(para.join(' ')));
  }
  return blocks;
}

/// Splits a `| a | b |` row, keeping `|` inside backticks and `\|`.
List<String> _splitRow(String row) {
  var body = row;
  if (body.startsWith('|')) body = body.substring(1);
  if (body.endsWith('|') && !body.endsWith(r'\|')) {
    body = body.substring(0, body.length - 1);
  }
  final cells = <String>[];
  final cell = StringBuffer();
  var inCode = false;
  for (var i = 0; i < body.length; i++) {
    final c = body[i];
    if (c == r'\' && i + 1 < body.length && body[i + 1] == '|') {
      cell.write('|');
      i++;
    } else if (c == '`') {
      inCode = !inCode;
      cell.write(c);
    } else if (c == '|' && !inCode) {
      cells.add(cell.toString().trim());
      cell.clear();
    } else {
      cell.write(c);
    }
  }
  cells.add(cell.toString().trim());
  return cells;
}
