import 'package:just_web_shell/just_web_shell.dart';

import '../app/core/constants/docs/docs_index.dart';
import '../app/core/constants/docs/markdown_blocks.dart';
import '../app/core/constants/features_data.dart';
import '../app/core/constants/roadmap_data.dart';
import '../app/core/constants/site_pages.dart';
import 'markdown_html.dart';

/// The HTML each page shows before Flutter starts, and all that crawlers
/// and visitors without JavaScript get: the site's header and footer, and
/// each page's words from the same content the Flutter views draw.
abstract final class PageHtml {
  /// The header, with [location]'s entry marked current.
  static String header(String location) {
    final b = StringBuffer()
      ..write('<header class="s-header"><div class="s-wrap">')
      ..write(
        '<a class="s-brand" href="/"><img src="/icons/Icon-192.png" alt="" '
        'width="28" height="28">${escapeHtml(SitePages.name)}</a>',
      )
      ..write('<nav class="s-nav" aria-label="Main">');
    for (final l in SiteNav.main) {
      final section = l.href.startsWith('/docs/') ? '/docs' : l.href;
      final current =
          !l.isExternal &&
              (location == section || location.startsWith('$section/'))
          ? ' aria-current="page"'
          : '';
      b.write(
        '<a href="${escapeHtml(l.href)}"$current${linkAttributes(l.href)}>'
        '${escapeHtml(l.label)}</a>',
      );
    }
    b.write('</nav></div></header>');
    return b.toString();
  }

  /// The footer, with the copyright for [year].
  static String footer(int year) {
    final b = StringBuffer()
      ..write('<footer class="s-footer"><div class="s-wrap">')
      ..write('<div class="s-footer-cols"><div>')
      ..write(
        '<a class="s-brand" href="/"><img src="/icons/Icon-192.png" alt="" '
        'width="28" height="28">${escapeHtml(SitePages.name)}</a>',
      )
      ..write('<p>${escapeHtml(SitePages.tagline)}</p>')
      ..write(
        '<p class="s-versions">${escapeHtml(SiteNav.versions)}</p></div>',
      );
    for (final (title, links) in SiteNav.footer) {
      b.write('<div><h2>${escapeHtml(title)}</h2><ul>');
      for (final l in links) {
        b.write('<li>${htmlLink(l.label, l.href)}</li>');
      }
      b.write('</ul></div>');
    }
    b
      ..write('</div>')
      ..write(
        '<p class="s-copy">© $year ${escapeHtml(SitePages.copyright)}</p>',
      )
      ..write('</div></footer>');
    return b.toString();
  }

  /// [copy]'s opening: pill, eyebrow, heading, lede, command, actions and
  /// note, beside its picture when it has one. [display] draws the heading
  /// as large as the home page does; [wordmark] draws the eyebrow as the
  /// brand's wordmark; [logo] lays it out as the home page does, centred in
  /// the first screen beside the logo card.
  static String hero(
    PageCopy copy, {
    bool display = false,
    bool wordmark = false,
    bool logo = false,
  }) {
    final text = StringBuffer();
    if (copy.badge case final badge?) {
      text.write('<p class="s-pill">${escapeHtml(badge)}</p>');
    }
    if (copy.eyebrow case final eyebrow?) {
      text.write(
        wordmark
            ? '<p class="s-wordmark">${escapeHtml(eyebrow)}</p>'
            : '<p class="s-eyebrow">${escapeHtml(eyebrow)}</p>',
      );
    }
    text
      ..write(
        '<h1 class="${display ? 's-display' : 's-h1'}">'
        '${escapeHtml(copy.heading)}</h1>',
      )
      ..write('<p class="s-lede">${escapeHtml(copy.lede)}</p>');
    if (copy.command case final command?) {
      text.write('<code class="s-cmd">${escapeHtml(command)}</code>');
    }
    if (copy.actions.isNotEmpty) {
      text.write('<div class="s-actions">${buttons(copy.actions)}</div>');
    }
    if (copy.note case final note?) {
      text.write('<p class="s-note">${escapeHtml(note)}</p>');
    }
    final image = copy.image;
    if (logo) {
      return '<section class="s-hero s-hero-home"><div class="s-wrap">'
          '<div class="s-home"><div>$text</div><div class="s-logo-card">'
          '<img src="/icons/Icon-512.png" alt="" width="176" height="176">'
          '</div></div></div></section>';
    }
    final inner = image == null
        ? '$text'
        : '<div class="s-split"><div>$text</div>'
              '<figure class="s-shot"><img src="${escapeHtml(image.url)}" '
              'alt="${escapeHtml(image.alt)}" width="${image.width}" '
              'height="${image.height}" fetchpriority="high"></figure></div>';
    return '<section class="s-hero"><div class="s-wrap">$inner</div>'
        '</section>';
  }

  static String buttons(List<SiteLink> links) => [
    for (final l in links)
      '<a class="s-btn${l.primary ? ' primary' : ''}" href="${escapeHtml(l.href)}"'
          '${linkAttributes(l.href)}>${escapeHtml(l.label)}</a>',
  ].join();

  /// A section headed by [heading], then [content] (HTML).
  static String section(SectionCopy heading, String content) {
    final b = StringBuffer()
      ..write('<section class="s-section"><div class="s-wrap">')
      ..write('<p class="s-eyebrow">${escapeHtml(heading.eyebrow)}</p>')
      ..write('<h2 class="s-h2">${escapeHtml(heading.title)}</h2>');
    if (heading.subtitle case final sub?) {
      b.write('<p class="s-sub">${escapeHtml(sub)}</p>');
    }
    b
      ..write(content)
      ..write('</div></section>');
    return b.toString();
  }

  static String _areaCard(FeatureArea area, {bool highlights = false}) {
    final b = StringBuffer()..write('<article class="s-card">');
    if (area.optIn) b.write('<p class="s-pill">Opt-in</p>');
    b
      ..write('<h3>${escapeHtml(area.name)}</h3>')
      ..write('<p>${escapeHtml(area.summary)}</p>');
    if (highlights && area.highlights.isNotEmpty) {
      b.write('<ul>');
      for (final h in area.highlights) {
        b.write('<li>${escapeHtml(h)}</li>');
      }
      b.write('</ul>');
    }
    b
      ..write(htmlLink('Read the docs', area.docsPath, cls: 's-more'))
      ..write('</article>');
    return b.toString();
  }

  // ── Pages ────────────────────────────────────────────────────────────

  /// [video]: its thumbnail linking to it on YouTube (the app plays it in
  /// place), then its chapters, each linking to where it starts.
  static String video(SiteVideo video) {
    final t = video.thumbnail;
    final b = StringBuffer()
      ..write(
        '<a class="s-video" href="${escapeHtml(video.watchUrl)}"${linkAttributes(video.watchUrl)} '
        'aria-label="${escapeHtml('Watch on YouTube: ${video.title}')}">'
        '<img src="${escapeHtml(t.url)}" alt="${escapeHtml(t.alt)}" width="${t.width}" '
        'height="${t.height}" loading="lazy">'
        '<span class="s-play" aria-hidden="true"></span>'
        '<span class="s-duration">${escapeHtml(video.length)}</span></a>',
      );
    if (video.chapters.isNotEmpty) {
      b.write('<ul class="s-chapters">');
      for (final c in video.chapters) {
        final href = video.watchAt(c.start);
        b.write(
          '<li><a href="${escapeHtml(href)}"${linkAttributes(href)}><b>${clockTime(c.start)}</b>'
          '${escapeHtml(c.title)}</a></li>',
        );
      }
      b.write('</ul>');
    }
    return b.toString();
  }

  /// [games], each its poster and words, linking to where it plays (the app
  /// plays them in place).
  static String games(List<SiteGame> games) {
    final b = StringBuffer('<div class="s-games">');
    for (final g in games) {
      final p = g.poster;
      final url = escapeHtml(g.url);
      final attrs = linkAttributes(g.url);
      b
        ..write('<article class="s-card s-game">')
        ..write(
          '<a class="s-game-shot" href="$url"$attrs '
          'aria-label="${escapeHtml('Play ${g.name} in your browser')}">'
          '<img src="${escapeHtml(p.url)}" alt="${escapeHtml(p.alt)}" '
          'width="${p.width}" height="${p.height}" loading="lazy">'
          '<span class="s-play" aria-hidden="true"></span></a>',
        )
        ..write('<div class="s-game-text">')
        ..write('<p class="s-eyebrow">${escapeHtml(g.genre)}</p>')
        ..write('<h3>${escapeHtml(g.name)}</h3>')
        ..write('<p>${escapeHtml('${g.tagline} ${g.description}')}</p>')
        ..write(
          '<ul class="s-tags">'
          '${g.tags.map((t) => '<li>${escapeHtml(t)}</li>').join()}</ul>',
        )
        ..write(
          '<p class="s-controls"><b>Controls</b> '
          '${escapeHtml(g.controls)}</p>',
        )
        ..write(
          '<a class="s-more" href="$url"$attrs>'
          '${escapeHtml('Play ${g.name}')}</a>',
        )
        ..write('</div></article>');
    }
    b.write('</div>');
    return b.toString();
  }

  static String home() =>
      hero(SitePages.home, display: true, wordmark: true, logo: true) +
      section(SitePages.homeTrailer, video(SitePages.trailer)) +
      section(SitePages.homeGames, games(SitePages.games)) +
      section(
        SitePages.homeSubsystems,
        '<div class="s-grid">'
        '${FeaturesData.home.map(_areaCard).join()}</div>'
        '<div class="s-actions">'
        '${buttons(const [SiteLink('See every feature', '/features')])}'
        '</div>',
      );

  static String features() {
    final b = StringBuffer()
      ..write(hero(SitePages.features))
      ..write('<section class="s-section"><div class="s-wrap">');
    for (final category in FeatureCategory.all) {
      final areas = FeaturesData.areas.where((x) => x.category == category);
      if (areas.isEmpty) continue;
      b
        ..write(
          '<div class="s-group"><h2 class="s-h2">${escapeHtml(category)}</h2>',
        )
        ..write('<div class="s-grid">')
        ..write(areas.map((x) => _areaCard(x, highlights: true)).join())
        ..write('</div></div>');
    }
    b.write('</div></section>');
    return b.toString();
  }

  static String editor() => hero(SitePages.editor);

  static String cli() => hero(SitePages.cli);

  /// Each template: its pictures, what it is and shows, how to start from
  /// it; then what they all share.
  static String templates() {
    final b = StringBuffer()
      ..write(hero(SitePages.templates))
      // As the app's picker: a card for each, linking to it below.
      ..write(
        '<section class="s-section s-section-first"><div class="s-wrap">'
        '<nav class="s-picker" aria-label="Templates">',
      );
    for (final s in SitePages.projectTemplates) {
      final poster = s.poster;
      b.write(
        '<a href="#${escapeHtml(s.id)}"><img src="${escapeHtml(poster.url)}" '
        'alt="" width="${poster.width}" height="${poster.height}" '
        'loading="lazy"><b>${escapeHtml(s.name)}</b>'
        // A line for each part of the kind, as the app's card.
        '${s.kind.split('·').map((part) => '<span>${escapeHtml(part.trim())}</span>').join()}'
        '</a>',
      );
    }
    b.write('</nav></div></section>');
    for (final s in SitePages.projectTemplates) {
      final repo = escapeHtml(s.repo);
      final attrs = linkAttributes(s.repo);
      final poster = s.poster;
      b
        ..write('<section class="s-section" id="${escapeHtml(s.id)}">')
        ..write('<div class="s-wrap"><article class="s-card s-template">')
        ..write('<div class="s-template-top"><div>')
        ..write(
          '<figure class="s-shot"><img src="${escapeHtml(poster.url)}" '
          'alt="${escapeHtml(poster.alt)}" width="${poster.width}" '
          'height="${poster.height}" loading="lazy"></figure>',
        )
        ..write('<div class="s-thumbs">');
      // As the app's picker: every picture, the poster first and lit.
      for (final shot in s.shots) {
        b.write(
          '<img src="${escapeHtml(shot.url)}" alt="${escapeHtml(shot.alt)}" '
          'width="${shot.width}" height="${shot.height}" loading="lazy">',
        );
      }
      b
        ..write('</div>')
        ..write('<p class="s-note">${escapeHtml(poster.alt)}</p>')
        ..write('</div><div>')
        ..write('<p class="s-eyebrow">${escapeHtml(s.kind)}</p>')
        ..write('<h2 class="s-h2">${escapeHtml(s.name)}</h2>')
        ..write('<p class="s-lede">${escapeHtml(s.tagline)}</p>')
        ..write('<p>${escapeHtml(s.description)}</p>')
        ..write(
          '<ul class="s-tags">'
          '${s.tags.map((t) => '<li>${escapeHtml(t)}</li>').join()}</ul>',
        )
        ..write(
          '<div class="s-actions"><a class="s-btn primary" href="$repo"'
          '$attrs>Get it on GitHub</a></div>',
        )
        ..write('</div></div><div class="s-template-more">')
        ..write('<h3>What it shows</h3><ul>');
      for (final h in s.highlights) {
        b.write('<li>${escapeHtml(h)}</li>');
      }
      b
        ..write('</ul><h3>Start from it</h3>')
        ..write(
          '<figure class="s-code"><figcaption>terminal</figcaption>'
          '<pre><code class="language-bash">${escapeHtml(s.getStarted)}'
          '</code></pre></figure>',
        )
        ..write('<p class="s-note">${escapeHtml(s.platforms)}</p>')
        ..write('</div></article></div></section>');
    }
    final grid = StringBuffer('<div class="s-grid">');
    for (final (title, body) in SitePages.templateBasics) {
      grid.write(
        '<article class="s-card"><h3>${escapeHtml(title)}</h3>'
        '<p>${escapeHtml(body)}</p></article>',
      );
    }
    grid.write('</div>');
    b.write(section(SitePages.templatesShared, '$grid'));
    return b.toString();
  }

  static String roadmap() {
    final b = StringBuffer()
      ..write(hero(SitePages.roadmap))
      ..write('<section class="s-section"><div class="s-wrap">');
    for (final status in RoadmapStatus.values) {
      final items = RoadmapData.items.where((i) => i.status == status);
      if (items.isEmpty) continue;
      final cls = switch (status) {
        RoadmapStatus.shipped => 's-shipped',
        RoadmapStatus.inProgress => 's-in-progress',
        RoadmapStatus.next => 's-next',
      };
      b
        ..write(
          '<h2 class="s-h2 s-status $cls">${escapeHtml(status.label)}</h2>',
        )
        ..write('<div class="s-grid">');
      for (final item in items) {
        b
          ..write('<article class="s-card">')
          ..write('<span class="s-when">${escapeHtml(item.when)}</span>')
          ..write('<h3>${escapeHtml(item.title)}</h3>')
          ..write('<p>${escapeHtml(item.description)}</p>');
        if (item.tags.isNotEmpty) {
          b.write(
            '<ul class="s-tags">'
            '${item.tags.map((t) => '<li>${escapeHtml(t)}</li>').join()}</ul>',
          );
        }
        if (item.url case final url?) {
          b.write(htmlLink('Read more', url, cls: 's-more'));
        }
        b.write('</article>');
      }
      b.write('</div>');
    }
    b.write('</div></section>');
    return b.toString();
  }

  static String notFound() => hero(SitePages.notFound);

  /// The docs page [page]: every page in the sidebar, the article, its
  /// outline, and the pages either side of it.
  static String doc(DocPage page) {
    final path = '/docs/${page.id}';
    final b = StringBuffer()
      ..write('<div class="s-docs">')
      ..write('<nav class="s-side" aria-label="Documentation">');
    for (final (group, pages) in DocsIndex.grouped) {
      b.write('<h2>${escapeHtml(group)}</h2><ul>');
      for (final p in pages) {
        final current = p.id == page.id ? ' aria-current="page"' : '';
        b.write(
          '<li><a href="/docs/${escapeHtml(p.id)}"$current>${escapeHtml(p.title)}</a></li>',
        );
      }
      b.write('</ul>');
    }
    b
      ..write('</nav>')
      ..write('<article class="s-article">')
      ..write('<p class="s-eyebrow">${escapeHtml(page.group)}</p>')
      ..write('<h1>${escapeHtml(page.title)}</h1>')
      ..write('<p class="s-lede">${escapeHtml(page.summary)}</p>')
      ..write(markdownToHtml(page.body));
    final prev = DocsIndex.previous(page.id);
    final next = DocsIndex.next(page.id);
    if (prev != null || next != null) {
      b.write('<nav class="s-pager" aria-label="More docs">');
      if (prev != null) {
        b.write(
          '<a href="/docs/${escapeHtml(prev.id)}"><span>Previous</span>'
          '${escapeHtml(prev.title)}</a>',
        );
      }
      if (next != null) {
        b.write(
          '<a class="next" href="/docs/${escapeHtml(next.id)}"><span>Next</span>'
          '${escapeHtml(next.title)}</a>',
        );
      }
      b.write('</nav>');
    }
    b
      ..write(
        '<a class="s-md" href="$path.md">This page as Markdown</a>'
        '</article>',
      )
      ..write(_toc(path, page.body))
      ..write('</div>');
    return b.toString();
  }

  /// The "On this page" list. The links carry the page's path because the
  /// pages' `<base href="/">` would send a bare `#id` to the home page.
  static String _toc(String path, String body) {
    final headings = [
      for (final block in parseMarkdown(body))
        if (block is MdHeading && block.level == 2) block,
    ];
    if (headings.isEmpty) return '';
    final b = StringBuffer()
      ..write('<nav class="s-toc" aria-label="On this page">')
      ..write('<h2>On this page</h2><ul>');
    for (final h in headings) {
      b.write(
        '<li><a href="$path#${escapeHtml(h.slug)}">'
        '${escapeHtml(h.text.replaceAll('`', ''))}</a></li>',
      );
    }
    b.write('</ul></nav>');
    return b.toString();
  }
}
