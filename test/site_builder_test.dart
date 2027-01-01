import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:just_game_engine_site/app/core/constants/docs/docs_index.dart';
import 'package:just_game_engine_site/app/core/constants/docs/markdown_blocks.dart';
import 'package:just_game_engine_site/app/core/constants/site.dart';
import 'package:just_game_engine_site/app/core/constants/site_pages.dart';
import 'package:just_game_engine_site/app/core/seo/head_sync.dart';
import 'package:just_game_engine_site/app/core/theme/app_palette.dart';
import 'package:just_game_engine_site/app/core/widgets/app_nav_bar.dart';
import 'package:just_game_engine_site/app/routes/app_router.dart';
import 'package:just_game_engine_site/site_builder/markdown_html.dart';
import 'package:just_game_engine_site/site_builder/palette.dart';
import 'package:just_game_engine_site/site_builder/static_site.dart';
import 'package:just_web_shell/build.dart';

void main() {
  final fonts = loadWebFonts(
    'lib/site_builder/fonts',
    EngineSite.fontFaces,
    extras: EngineSite.fontLicences,
  );
  final files = EngineSite(
    template: File('web/index.html').readAsStringSync(),
    fonts: fonts,
    buildDate: DateTime.utc(2026, 11, 7),
  ).shell().textFiles();
  final firebase =
      jsonDecode(File('firebase.json').readAsStringSync())['hosting']
          as Map<String, Object?>;
  // The rules are regexes: `firebase serve` on Windows ignores glob
  // `source` redirects, so a regex is what can be tried before deploying.
  final redirectRules = [
    for (final r in firebase['redirects'] as List)
      (RegExp((r as Map)['regex'] as String), r['destination'] as String),
  ];
  String? redirectFor(String path) {
    for (final (re, to) in redirectRules) {
      if (re.hasMatch(path)) return to;
    }
    return null;
  }

  group('pure Dart', () {
    // tool/build.dart runs these with `dart run`, where Flutter isn't.
    test('content and the page builder import no Flutter', () {
      for (final dir in ['lib/app/core/constants', 'lib/site_builder']) {
        for (final f in Directory(dir).listSync(recursive: true)) {
          if (f is! File || !f.path.endsWith('.dart')) continue;
          // The directives at the top; the guides' code samples in
          // docs_pages.g.dart have import lines of their own.
          final directives = f.readAsLinesSync().takeWhile(
            (l) =>
                l.isEmpty ||
                l.startsWith('//') ||
                l.startsWith('import ') ||
                l.startsWith('export ') ||
                l.startsWith('library') ||
                l.startsWith('    '),
          );
          for (final line in directives) {
            if (!line.startsWith('import ')) continue;
            final ok =
                line.contains("'dart:") && !line.contains("'dart:ui") ||
                line.contains("'package:just_web_shell/just_web_shell.dart'") ||
                (!line.contains("'package:") &&
                    !line.contains('/widgets/') &&
                    !line.contains('/theme/') &&
                    !line.contains('/utils/') &&
                    !line.contains('/modules/'));
            expect(ok, isTrue, reason: '${f.path}: $line');
          }
        }
      }
    });

    test('the pages\' palette is the app\'s', () {
      Map<String, int> argb(AppPalette p) => {
        'bg': p.bg.toARGB32(),
        'bgElevated': p.bgElevated.toARGB32(),
        'surface': p.surface.toARGB32(),
        'surfaceAlt': p.surfaceAlt.toARGB32(),
        'border': p.border.toARGB32(),
        'borderStrong': p.borderStrong.toARGB32(),
        'textPrimary': p.textPrimary.toARGB32(),
        'textSecondary': p.textSecondary.toARGB32(),
        'textMuted': p.textMuted.toARGB32(),
        'accent': p.accent.toARGB32(),
        'accentText': p.accentText.toARGB32(),
        'onAccent': p.onAccent.toARGB32(),
        'success': p.success.toARGB32(),
        'warning': p.warning.toARGB32(),
        'info': p.info.toARGB32(),
        'codeBg': p.codeBg.toARGB32(),
        'codeHeader': p.codeHeader.toARGB32(),
        'codeBorder': p.codeBorder.toARGB32(),
        'codeText': p.codeText.toARGB32(),
        'codeMuted': p.codeMuted.toARGB32(),
      };
      expect(ShellPalette.dark, argb(AppPalette.dark));
      expect(ShellPalette.light, argb(AppPalette.light));
    });
  });

  group('pages', () {
    test('every page has its own file, title and canonical URL', () {
      final titles = <String>{};
      for (final page in SitePages.all) {
        final html = files[ShellSite.fileFor(page.path)];
        expect(html, isNotNull, reason: page.path);
        expect(titles.add(page.title), isTrue, reason: 'title ${page.title}');
        expect(page.description.trim(), isNotEmpty, reason: page.path);
        final canonical = page.path == '/'
            ? Links.site
            : '${Links.site}${page.path}';
        expect(html, contains('<link rel="canonical" href="$canonical">'));
        expect(
          RegExp('<h1[ >]').allMatches(html!).length,
          1,
          reason: page.path,
        );
        expect(html, contains('<main id="main">'));
        expect(html, contains('application/ld+json'));
      }
    });

    test('the docs pages hold the whole guide, with the app\'s anchors', () {
      for (final page in DocsIndex.pages) {
        final html = files['docs/${page.id}.html']!;
        for (final h in RegExp(
          r'^## (.+)$',
          multiLine: true,
        ).allMatches(page.body)) {
          expect(
            html,
            contains('<h2 id="${slugify(h[1]!)}'),
            reason: '${page.id}: ${h[1]}',
          );
        }
        expect(html, contains('href="/docs/${page.id}.md"'));
      }
    });

    test('404.html is kept out of search results', () {
      expect(files['404.html'], contains('noindex, nofollow'));
      expect(files['404.html'], isNot(contains('rel="canonical"')));
    });

    test('every link to this site goes somewhere', () {
      final pages = {for (final p in SitePages.all) p.path};
      for (final MapEntry(key: file, value: html) in files.entries.where(
        (e) => e.key.endsWith('.html'),
      )) {
        for (final m in RegExp(r'href="(/[^"]*)"').allMatches(html)) {
          final path = m[1]!.split('#').first.split('?').first;
          final ok =
              pages.contains(path) ||
              redirectFor(path) != null ||
              File('web$path').existsSync() ||
              fonts.files.containsKey(path.substring(1));
          expect(ok, isTrue, reason: '$file links to $path');
        }
      }
    });

    test('the sitemap lists every page; robots.txt points at it', () {
      final xml = files['sitemap.xml']!;
      for (final page in SitePages.all) {
        final url = page.path == '/' ? Links.site : '${Links.site}${page.path}';
        expect(xml, contains('<loc>$url</loc>'));
      }
      expect(
        files['robots.txt'],
        contains('Sitemap: ${Links.site}/sitemap.xml'),
      );
    });

    test('the share picture is there', () {
      expect(File('web/og/default.png').existsSync(), isTrue);
    });

    test('the home page shows the trailer and describes it', () {
      const video = SitePages.trailer;
      final html = files['index.html']!;
      expect(html, contains('href="${video.watchUrl}"'));
      expect(html, contains(video.thumbnail.url));
      expect(html, contains('"@type": "VideoObject"'));
      expect(html, contains('"duration": "PT1M30S"'));
      expect(html, contains('"@type": "Clip"'));
    });

    test('the home page shows each game, linking to where it plays', () {
      final html = files['index.html']!;
      expect(html, contains(SitePages.homeGames.title));
      for (final game in SitePages.games) {
        expect(html, contains('href="${game.url}"'), reason: game.id);
        expect(html, contains(game.poster.url), reason: game.id);
        expect(html, contains('<h3>${game.name}</h3>'), reason: game.id);
      }
    });
  });

  group('the templates', () {
    test('the page shows each one, linking to its repository', () {
      final html = files['templates.html']!;
      for (final s in SitePages.projectTemplates) {
        expect(html, contains('href="${s.repo}"'), reason: s.id);
        expect(html, contains('id="${s.id}"'), reason: s.id);
        expect(html, contains('<a href="#${s.id}">'), reason: 'the picker');
        expect(html, contains('<h2 class="s-h2">${s.name}</h2>'));
        for (final shot in s.shots) {
          expect(html, contains(shot.url), reason: s.id);
        }
        expect(html, contains('git clone ${s.repo} my_game'), reason: s.id);
      }
      expect(html, contains('"@type": "SoftwareSourceCode"'));
      for (final (title, _) in SitePages.templateBasics) {
        expect(html, contains('<h3>$title</h3>'));
      }
    });

    // A template's pictures share one shape, so its gallery keeps its height
    // from one to the next; near 16:9, so the picker's and the thumbnails'
    // 16:9 crops lose next to nothing.
    test('their pictures are assets of the app, one shape near 16:9', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      for (final s in SitePages.projectTemplates) {
        expect(s.shots, isNotEmpty, reason: s.id);
        final poster = s.poster;
        expect(
          poster.width / poster.height,
          closeTo(16 / 9, 0.1),
          reason: poster.asset,
        );
        for (final shot in s.shots) {
          final file = File(shot.asset);
          expect(file.existsSync(), isTrue, reason: shot.asset);
          expect(
            pubspec,
            contains('- ${file.parent.path.replaceAll(r'\', '/')}/'),
            reason: shot.asset,
          );
          expect(
            shot.width * poster.height,
            shot.height * poster.width,
            reason: shot.asset,
          );
        }
      }
    });

    test('each has its own id and a repository on the org', () {
      final ids = <String>{};
      for (final s in SitePages.projectTemplates) {
        expect(ids.add(s.id), isTrue, reason: s.id);
        expect(s.repo, startsWith('${Links.org}/'), reason: s.id);
        expect(s.highlights, isNotEmpty, reason: s.id);
        expect(s.tags, isNotEmpty, reason: s.id);
      }
    });
  });

  group('the games', () {
    test('their posters and icons are assets of the app', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      for (final game in SitePages.games) {
        for (final asset in [game.poster.asset, game.icon]) {
          final file = File(asset);
          expect(file.existsSync(), isTrue, reason: asset);
          expect(
            pubspec,
            contains('- ${file.parent.path.replaceAll(r'\', '/')}/'),
            reason: asset,
          );
        }
      }
    });

    test('each has its own id and an https address of its own', () {
      final ids = <String>{};
      for (final game in SitePages.games) {
        expect(ids.add(game.id), isTrue, reason: game.id);
        final url = Uri.parse(game.url);
        expect(url.scheme, 'https', reason: game.id);
        expect(url.host, endsWith('.play.justunknown.com'), reason: game.id);
        expect(game.tags, isNotEmpty, reason: game.id);
      }
    });
  });

  group('the trailer', () {
    const video = SitePages.trailer;

    test('its thumbnail is an asset of the app', () {
      final file = File(video.thumbnail.asset);
      expect(file.existsSync(), isTrue);
      final pubspec = File('pubspec.yaml').readAsStringSync();
      expect(pubspec, contains('- ${file.parent.path.replaceAll(r'\', '/')}/'));
    });

    test('its chapters start at 0, in order, inside the video', () {
      expect(video.chapters.first.start, 0);
      for (var i = 1; i < video.chapters.length; i++) {
        expect(
          video.chapters[i].start,
          greaterThan(video.chapters[i - 1].start),
        );
      }
      expect(video.chapters.last.start, lessThan(video.seconds));
    });

    test('its links and length', () {
      expect(video.length, '1:30');
      expect(video.isoDuration, 'PT1M30S');
      expect(video.watchAt(16), '${video.watchUrl}&t=16s');
      expect(
        video.playerUrl(),
        startsWith('https://www.youtube-nocookie.com/'),
      );
      expect(video.playerUrl(start: 32), endsWith('&start=32'));
      expect(DateTime.tryParse(video.uploaded), isNotNull);
    });
  });

  group('hosting', () {
    test('clean URLs, real 404s and no catch-all rewrite', () {
      expect(firebase['cleanUrls'], isTrue);
      expect(firebase['trailingSlash'], isFalse);
      expect(firebase['rewrites'], isNull);
    });

    test('every 1.x docs id redirects to its page, and only those', () {
      for (final MapEntry(:key, :value) in DocsIndex.aliases.entries) {
        expect(redirectFor('/docs/$key'), '/docs/$value', reason: key);
      }
      expect(redirectFor('/docs'), '/docs/${DocsIndex.defaultId}');
      for (final page in SitePages.all) {
        expect(redirectFor(page.path), isNull, reason: page.path);
      }
    });

    test('firebase.json holds the rules tool/build.dart writes', () {
      final rules =
          jsonDecode(jsonEncode(EngineSite.hosting.firebase()))
              as Map<String, dynamic>;
      expect(
        rules,
        // The section's other keys (predeploy) are its own: the tool keeps
        // them.
        {for (final key in rules.keys) key: firebase[key]},
        reason: 'Run dart run tool/build.dart --stage static.',
      );
    });

    test('rules are regexes, which `firebase serve` applies too', () {
      for (final key in ['redirects', 'headers']) {
        for (final rule in firebase[key] as List) {
          expect((rule as Map).containsKey('regex'), isTrue, reason: '$rule');
        }
      }
    });
  });

  group('the app agrees', () {
    test('the nav bar shows SiteNav.main', () {
      expect(
        [for (final i in AppNavBar.items) (i.label, i.route)],
        [for (final l in SiteNav.main) (l.label, l.href)],
      );
    });

    test('every page has a route', () {
      final paths = AppRouter().routes.map((r) => r.path).toSet();
      for (final page in SitePages.fixed) {
        expect(paths, contains(page.path));
      }
      expect(paths, contains('/docs/:section'));
    });

    test('pages are found by path, old docs ids by where they moved', () {
      expect(SitePages.forPath('/'), SitePages.home);
      expect(SitePages.forPath('/features/'), SitePages.features);
      expect(SitePages.forPath('/docs')?.path, '/docs/introduction');
      expect(SitePages.forPath('/docs/physics')?.path, '/docs/physics-2d');
      expect(SitePages.forPath('/docs/nope'), isNull);
      expect(SitePages.forPath('/nope'), isNull);
      expect(
        headFor('/docs/ecs#queries').canonical(SitePages.identity),
        '${Links.site}/docs/ecs',
      );
      expect(headFor('/nope').noindex, isTrue);
    });
  });

  group('markdownToHtml', () {
    test('writes each block kind', () {
      final html = markdownToHtml('''
## A & B

Use `a < b` and **bold** [docs](/docs/ecs).

```dart lib/main.dart
void main() {}
```

> **Tip:** try it.

| a | b |
|---|---|
| 1 | 2 |
''');
      expect(html, contains('<h2 id="a-b">A &amp; B</h2>'));
      expect(html, contains('<code>a &lt; b</code>'));
      expect(html, contains('<a href="/docs/ecs">docs</a>'));
      expect(html, contains('<figcaption>lib/main.dart</figcaption>'));
      expect(html, contains('class="language-dart"'));
      expect(html, contains('<aside class="s-callout s-tip">'));
      expect(html, contains('<th>a</th>'));
    });

    test('drops unsafe links and opens others in a new tab', () {
      expect(inlineHtml('[x](javascript:alert(1))'), isNot(contains('href')));
      expect(
        inlineHtml('[pub](https://pub.dev)'),
        '<a href="https://pub.dev" rel="noopener" target="_blank">pub</a>',
      );
    });
  });
}
