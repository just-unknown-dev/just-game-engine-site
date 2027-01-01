import 'package:just_web_shell/just_web_shell.dart';

import '../app/core/constants/docs/docs_index.dart';
import '../app/core/constants/features_data.dart';
import '../app/core/constants/site.dart';
import '../app/core/constants/site_pages.dart';
import 'page_html.dart';
import 'shell_css.dart';

/// This site's pages around the Flutter build, made with just_web_shell:
/// each route's `<head>` and JSON-LD, the content it shows before Flutter
/// starts ([PageHtml]), its CSS and fonts, and how Firebase serves it.
final class EngineSite {
  EngineSite({
    required this.template,
    required this.fonts,
    this.site = SitePages.identity,
    DateTime? buildDate,
  }) : buildDate = buildDate ?? DateTime.now().toUtc();

  /// The built `index.html`, with just_web_shell's slots.
  final String template;
  final WebFontSet fonts;
  final SiteIdentity site;
  final DateTime buildDate;

  /// The pages' fonts: the app's faces cut to Latin (`tool/subset_fonts.py`
  /// makes them into `lib/site_builder/fonts`).
  static const fontFaces = [
    WebFont('Inter', 400, 'Inter-Regular', preload: true),
    WebFont('Inter', 600, 'Inter-SemiBold'),
    WebFont('SpaceGrotesk', 500, 'SpaceGrotesk-Medium'),
    WebFont('SpaceGrotesk', 700, 'SpaceGrotesk-Bold', preload: true),
    WebFont('FiraCode', 400, 'FiraCode-Regular'),
    WebFont('MajorMonoDisplay', 400, 'MajorMonoDisplay-Regular'),
  ];

  static const fontLicences = [
    'OFL-Inter.txt',
    'OFL-SpaceGrotesk.txt',
    'OFL-FiraCode.txt',
    'OFL-MajorMonoDisplay.txt',
  ];

  /// How Firebase serves the site (`tool/build.dart` writes it into
  /// `firebase.json`): the 1.x docs ids move to their pages, and the app's
  /// fonts, pictures and the docs for AI tools get their cache times.
  static final hosting = HostingRules(
    redirects: {
      '/docs': '/docs/${DocsIndex.defaultId}',
      '/examples': '/',
      for (final MapEntry(:key, :value) in DocsIndex.aliases.entries)
        '/docs/$key': '/docs/$value',
    },
    cache: const [
      ...HostingRules.flutterCache,
      CacheRule(r'^/assets/assets/fonts/', 'public, max-age=2592000'),
      CacheRule(
        r'^/assets/assets/(screenshots|icons)/',
        'public, max-age=86400, stale-while-revalidate=604800',
      ),
      CacheRule(
        r'^/(docs/[a-z0-9-]+\.md|llms(-full)?\.txt|sitemap\.xml|robots\.txt)$',
        'public, max-age=3600',
      ),
    ],
  );

  List<Map<String, Object?>> get _base => [
    JsonLd.organization(
      id: site.publisherId!,
      name: 'Just Unknown',
      url: Links.company,
      sameAs: const [Links.org, Links.publisher, Links.discord],
    ),
    JsonLd.website(site),
  ];

  ShellPage _page(
    PageCopy copy,
    String main, {
    List<Map<String, Object?>> nodes = const [],
    String type = 'WebPage',
    String ogType = 'website',
    List<LinkTag> links = const [],
    String? shellClass,
    double priority = 0.8,
  }) {
    final head = PageHead(
      path: copy.path,
      title: copy.title,
      description: copy.description,
      ogType: ogType,
      links: links,
    );
    return ShellPage(
      head: PageHead(
        path: head.path,
        title: head.title,
        description: head.description,
        ogType: ogType,
        links: links,
        jsonLd: [
          ..._base,
          JsonLd.webPage(site, head, type: type),
          ...nodes,
        ],
      ),
      body:
          '${PageHtml.header(copy.path)}<main id="main">$main</main>'
          '${PageHtml.footer(buildDate.year)}',
      shellClass: shellClass,
      priority: priority,
    );
  }

  ShellPage _doc(DocPage page) {
    final copy = SitePages.doc(page);
    final head = PageHead(
      path: copy.path,
      title: copy.title,
      description: copy.description,
    );
    return _page(
      copy,
      PageHtml.doc(page),
      ogType: 'article',
      shellClass: 's-docs-page',
      priority: 0.7,
      links: [LinkTag('alternate', '${copy.path}.md', type: 'text/markdown')],
      nodes: [
        JsonLd.article(
          site,
          head,
          headline: page.title,
          section: page.group,
          keywords: page.keywords,
          about: {
            '@type': 'SoftwareApplication',
            'name': SitePages.name,
            'softwareVersion': docsEngineVersion,
          },
        ),
        JsonLd.breadcrumbs(site, [
          ('Docs', '/docs/${DocsIndex.defaultId}'),
          (page.title, copy.path),
        ]),
      ],
    );
  }

  static Map<String, Object?> _video(SiteIdentity site, SiteVideo v) =>
      JsonLd.video(
        site,
        path: '/',
        key: v.id,
        name: v.title,
        description: v.description,
        thumbnails: [
          v.thumbnail.url,
          'https://i.ytimg.com/vi/${v.id}/maxresdefault.jpg',
        ],
        uploadDate: v.uploaded,
        duration: Duration(seconds: v.seconds),
        contentUrl: v.watchUrl,
        embedUrl: v.embedUrl,
        width: v.thumbnail.width,
        height: v.thumbnail.height,
        familyFriendly: true,
        clips: [
          for (final (i, c) in v.chapters.indexed)
            VideoClip(
              c.title,
              c.start,
              i + 1 < v.chapters.length ? v.chapters[i + 1].start : v.seconds,
              url: v.watchAt(c.start),
            ),
        ],
      );

  /// The whole site: every page, `404.html`, `sitemap.xml`, `robots.txt`
  /// and the pages' fonts.
  ShellSite shell() => ShellSite(
    site: site,
    template: template,
    css: shellCss(fontFaces: fonts.css),
    links: fonts.preloads,
    files: fonts.files,
    notFound: _page(SitePages.notFound, PageHtml.notFound()),
    pages: [
      _page(
        SitePages.home,
        PageHtml.home(),
        priority: 1,
        nodes: [
          JsonLd.software(
            site,
            path: '/',
            name: SitePages.name,
            description: SitePages.home.description,
            version: Versions.engine,
            operatingSystem: 'Android, iOS, Windows, macOS, Linux, Web',
            license: _license,
            sameAs: const [Links.engineRepo, Links.enginePub, Links.youtube],
          ),
          _video(site, SitePages.trailer),
        ],
      ),
      _page(
        SitePages.features,
        PageHtml.features(),
        type: 'CollectionPage',
        nodes: [
          JsonLd.itemList(site, [
            for (final area in FeaturesData.areas) (area.name, area.docsPath),
          ]),
        ],
      ),
      _page(
        SitePages.editor,
        PageHtml.editor(),
        nodes: [
          JsonLd.software(
            site,
            path: SitePages.editor.path,
            name: 'just_game_engine_editor',
            description: SitePages.editor.description,
            version: Versions.editor,
            operatingSystem: 'Windows, macOS, Linux',
            license: _license,
            sameAs: const [Links.editorRepo, Links.editorPub],
          ),
        ],
      ),
      _page(
        SitePages.cli,
        PageHtml.cli(),
        nodes: [
          JsonLd.software(
            site,
            path: SitePages.cli.path,
            name: 'just (just_core_cli and just_game_engine_cli)',
            description: SitePages.cli.description,
            version: Versions.coreCli,
            operatingSystem: 'Windows, macOS, Linux',
            license: _license,
            sameAs: const [
              Links.coreCliRepo,
              Links.coreCliPub,
              Links.gameCliPub,
            ],
          ),
        ],
      ),
      _page(
        SitePages.templates,
        PageHtml.templates(),
        type: 'CollectionPage',
        nodes: [
          JsonLd.itemList(site, [
            for (final s in SitePages.projectTemplates) (s.name, s.repo),
          ]),
          for (final s in SitePages.projectTemplates)
            {
              '@type': 'SoftwareSourceCode',
              '@id': '${site.absolute(SitePages.templates.path)}#${s.id}',
              'name': 'Just Game Engine ${s.name} template',
              'description': '${s.tagline} ${s.description}',
              'codeRepository': s.repo,
              'programmingLanguage': 'Dart',
              'runtimePlatform': 'Flutter',
              'image': site.absolute(s.poster.url),
            },
        ],
      ),
      _page(SitePages.roadmap, PageHtml.roadmap()),
      for (final page in DocsIndex.pages) _doc(page),
    ],
  );

  static const _license = 'https://opensource.org/license/bsd-3-clause';
}
