import 'package:just_web_shell/just_web_shell.dart';

import '../app/core/constants/docs/markdown_blocks.dart';

/// The docs' Markdown subset as HTML, block by block from the parser
/// `MarkdownView` draws, so headings get the same ids as in the app.
String markdownToHtml(String source) {
  final b = StringBuffer();
  for (final block in parseMarkdown(source)) {
    switch (block) {
      case MdHeading(:final level, :final text, :final slug):
        b.write(
          '<h$level id="${escapeHtml(slug)}">${inlineHtml(text)}</h$level>',
        );
      case MdParagraph(:final text):
        b.write('<p>${inlineHtml(text)}</p>');
      case MdList(:final ordered, :final items):
        final tag = ordered ? 'ol' : 'ul';
        b.write('<$tag>');
        for (final item in items) {
          b.write('<li>${inlineHtml(item)}</li>');
        }
        b.write('</$tag>');
      case MdCode(:final language, :final title, :final code):
        b.write('<figure class="s-code">');
        if (title != null) {
          b.write('<figcaption>${escapeHtml(title)}</figcaption>');
        }
        b.write(
          '<pre><code class="language-${escapeHtml(language)}">${escapeHtml(code)}'
          '</code></pre></figure>',
        );
      case MdCallout(:final kind, :final text):
        b.write('<aside class="s-callout s-$kind">');
        for (final para in text.split('\n\n')) {
          b.write('<p>${inlineHtml(para)}</p>');
        }
        b.write('</aside>');
      case MdTable(:final header, :final rows):
        b.write('<div class="s-table"><table><thead><tr>');
        for (final cell in header) {
          b.write('<th>${inlineHtml(cell)}</th>');
        }
        b.write('</tr></thead><tbody>');
        for (final row in rows) {
          b.write('<tr>');
          for (final cell in row) {
            b.write('<td>${inlineHtml(cell)}</td>');
          }
          b.write('</tr>');
        }
        b.write('</tbody></table></div>');
    }
    b.write('\n');
  }
  return b.toString();
}

/// [text]'s inline Markdown as HTML: `code`, **bold** and [links](url). A
/// link to anywhere but this site, `http(s)` or `mailto` stays text.
String inlineHtml(String text) {
  final b = StringBuffer();
  var last = 0;
  for (final m in inlineToken.allMatches(text)) {
    if (m.start > last) b.write(escapeHtml(text.substring(last, m.start)));
    if (m.group(1) case final code?) {
      b.write('<code>${escapeHtml(code.substring(1, code.length - 1))}</code>');
    } else if (m.group(3) case final bold?) {
      b.write('<strong>${inlineHtml(bold)}</strong>');
    } else {
      final label = inlineHtml(m.group(5)!);
      final href = safeHref(m.group(6)!);
      b.write(
        href == null
            ? label
            : '<a href="${escapeHtml(href)}"${linkAttributes(href)}>$label</a>',
      );
    }
    last = m.end;
  }
  if (last < text.length) b.write(escapeHtml(text.substring(last)));
  return b.toString();
}
