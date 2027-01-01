import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:just_game_engine_site/app/core/constants/docs/docs_index.dart';
import 'package:just_game_engine_site/app/core/constants/site_pages.dart';
import 'package:just_game_engine_site/app/core/theme/app_palette.dart';
import 'package:just_game_engine_site/app/core/theme/app_theme.dart';
import 'package:just_game_engine_site/app/core/theme/theme_cubit.dart';
import 'package:just_game_engine_site/app/core/widgets/app_nav_bar.dart';
import 'package:just_game_engine_site/app/core/widgets/code_block.dart';
import 'package:just_game_engine_site/app/core/widgets/code_highlighter.dart';
import 'package:just_game_engine_site/app/core/widgets/game_showcase.dart';
import 'package:just_game_engine_site/app/core/widgets/markdown_view.dart';
import 'package:just_game_engine_site/app/core/widgets/video_embed.dart';
import 'package:just_game_engine_site/app/routes/app_router.dart';

Widget _app(Widget child) => MaterialApp(
  theme: AppTheme.dark,
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

/// Runs the whole app in a desktop-sized window and opens [path].
Future<AppRouter> _openPage(WidgetTester tester, String path) async {
  tester.view.physicalSize = const Size(1280, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = AppRouter();
  await tester.pumpWidget(
    BlocProvider(
      create: (_) => ThemeCubit(),
      child: MaterialApp.router(
        theme: AppTheme.dark,
        routerConfig: router.config(),
      ),
    ),
  );
  await router.navigatePath(path);
  await tester.pump(const Duration(milliseconds: 500));
  return router;
}

/// The open page's own scroll view (inside AppScaffold).
final _pageScrollable = find
    .descendant(
      of: find.byType(CustomScrollView),
      matching: find.byType(Scrollable),
    )
    .first;

ScrollPosition _pagePosition(WidgetTester tester) =>
    tester.state<ScrollableState>(_pageScrollable).position;

void main() {
  // Tests have no network, so fonts come from assets/fonts. Load every face
  // up front, as main.dart does: a font that finishes loading during a test
  // schedules a relayout after its tree is gone, which fails the test.
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await GoogleFonts.pendingFonts([
      GoogleFonts.majorMonoDisplay(),
      GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w500),
      GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w600),
      GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w700),
      GoogleFonts.inter(),
      GoogleFonts.inter(fontWeight: FontWeight.w500),
      GoogleFonts.inter(fontWeight: FontWeight.w600),
      GoogleFonts.inter(fontWeight: FontWeight.w700),
      GoogleFonts.firaCode(),
    ]);
  });

  group('CodeBlock', () {
    testWidgets('renders the code and a copy button', (tester) async {
      await tester.pumpWidget(_app(const CodeBlock(code: 'void main() {}')));
      expect(find.textContaining('main', findRichText: true), findsWidgets);
      expect(find.byIcon(Icons.content_copy_rounded), findsOneWidget);
    });

    testWidgets('shows the title in the header', (tester) async {
      await tester.pumpWidget(
        _app(const CodeBlock(code: 'x', title: 'lib/main.dart')),
      );
      expect(find.text('lib/main.dart'), findsOneWidget);
    });
  });

  group('CodeHighlighter', () {
    const base = TextStyle();

    test('colours Dart keywords and types', () {
      final spans = CodeHighlighter(
        'dart',
        base: base,
      ).line('final e = Engine();');
      final keyword = spans.firstWhere((s) => s.text == 'final');
      final type = spans.firstWhere((s) => s.text == 'Engine');
      expect(keyword.style?.color, CodeHighlighter.keyword);
      expect(type.style?.color, CodeHighlighter.type);
    });

    test('colours a shell command and its comment', () {
      final spans = CodeHighlighter(
        'bash',
        base: base,
      ).line('just game run   # with the editor');
      expect(spans.first.style?.color, CodeHighlighter.command);
      expect(spans.last.style?.color, CodeHighlighter.comment);
    });

    test('colours YAML keys', () {
      final spans = CodeHighlighter(
        'yaml',
        base: base,
      ).line('  just_game_engine: ^2.0.0-dev.2');
      expect(
        spans.any(
          (s) =>
              s.text == 'just_game_engine' &&
              s.style?.color == CodeHighlighter.type,
        ),
        isTrue,
      );
    });
  });

  group('MarkdownView', () {
    const source = '''
## Install it

Add **the engine** with `flutter pub add`. See [the docs](/docs/ecs).

- one
- two
  continued

### Details

```dart lib/main.dart
void main() {}
```

> **Note:** a callout.

| Name | Value |
|---|---|
| `a \\| b` | 1 |

## Next part
''';

    test('outline lists the ## headings with slugs', () {
      final outline = MarkdownView.outline(source);
      expect(outline.map((h) => h.text), ['Install it', 'Next part']);
      expect(outline.map((h) => h.slug), ['install-it', 'next-part']);
    });

    testWidgets('renders every block kind', (tester) async {
      await tester.pumpWidget(_app(const MarkdownView(source)));
      expect(find.text('Install it'), findsOneWidget);
      expect(find.text('Details'), findsOneWidget);
      expect(find.text('lib/main.dart'), findsOneWidget);
      expect(find.byType(CodeBlock), findsOneWidget);
      expect(find.byType(Table), findsOneWidget);
      expect(find.byIcon(Icons.info_outline_rounded), findsOneWidget);
      expect(
        find.textContaining('two continued', findRichText: true),
        findsOneWidget,
      );
    });

    // The pages come from the engine's guides, so check that each one
    // renders, and that its code fences and tables come out as such.
    testWidgets('renders every docs page', (tester) async {
      tester.view.physicalSize = const Size(1200, 800);
      addTearDown(tester.view.resetPhysicalSize);
      for (final page in DocsIndex.pages) {
        await tester.pumpWidget(_app(MarkdownView(page.body)));
        expect(tester.takeException(), isNull, reason: page.id);
        final fences = RegExp(
          r'^```',
          multiLine: true,
        ).allMatches(page.body).length;
        expect(
          find.byType(CodeBlock),
          findsNWidgets(fences ~/ 2),
          reason: page.id,
        );
      }
    });

    test('slugify makes URL-friendly ids', () {
      expect(slugify('Engine & lifecycle'), 'engine-lifecycle');
      expect(slugify('`GameWidget` options'), 'gamewidget-options');
    });
  });

  group('VideoEmbed', () {
    testWidgets('shows the poster, its length and the chapters', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 1000);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(_app(const VideoEmbed(video: SitePages.trailer)));
      expect(find.byType(Image), findsOneWidget);
      expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
      expect(find.text('1:30'), findsOneWidget);
      for (final c in SitePages.trailer.chapters) {
        expect(find.text(c.title), findsOneWidget);
      }
      expect(find.text('Watch on YouTube'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('^Play the video: ')),
        findsOneWidget,
      );
    });
  });

  group('GameShowcase', () {
    testWidgets('shows a tab per game, and the picked one on the stage', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 1600);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(_app(const GameShowcase(games: SitePages.games)));
      final [first, second, ...] = SitePages.games;

      // A tab for each game, with its genre.
      for (final g in SitePages.games) {
        expect(find.text(g.genre), findsOneWidget, reason: g.id);
      }
      // The first game is on the stage. Off the web, it plays in a new tab.
      expect(find.text('${first.tagline} ${first.description}'), findsOne);
      expect(find.text(first.controls), findsOneWidget);
      expect(
        find.bySemanticsLabel('Play ${first.name} in a new tab'),
        findsOneWidget,
      );
      expect(find.text('Open in a new tab'), findsOneWidget);

      await tester.tap(find.text(second.name));
      await tester.pumpAndSettle();
      expect(find.text('${second.tagline} ${second.description}'), findsOne);
      expect(find.text(second.controls), findsOneWidget);
      expect(
        find.bySemanticsLabel('Play ${second.name} in a new tab'),
        findsOneWidget,
      );
      for (final tag in second.tags) {
        expect(find.text(tag), findsOneWidget, reason: tag);
      }
    });
  });

  group('EditorView', () {
    // Sections build as they scroll in, so scroll down to the shortcuts:
    // an error painting a key cap (which hides its label) fails the test.
    testWidgets('draws the shortcut key caps', (tester) async {
      await _openPage(tester, '/editor');
      await tester.scrollUntilVisible(
        find.text('The keys to learn first.'),
        400,
        scrollable: _pageScrollable,
      );
      await tester.pump();
      expect(find.text('Restart the play-test'), findsOneWidget);
      expect(find.text('Shift'), findsWidgets);
      expect(find.text('F10'), findsOneWidget);
    });
  });

  group('HomeView', () {
    // What's new is screens below the hero, further than the page builds
    // ahead of the view, so the badge has to reach a section not yet built.
    testWidgets('the hero badge scrolls to what is new', (tester) async {
      await _openPage(tester, '/');
      final heading = find.text(
        'Characters that come alive, worlds that go on.',
      );
      expect(heading, findsNothing, reason: 'not built yet');

      await tester.tap(find.text(SitePages.home.badge!));
      // The background animates for ever, so pump rather than settle.
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(heading, findsOneWidget);
      final top = tester.getTopLeft(heading).dy;
      expect(top, inInclusiveRange(0, 450), reason: 'near the top');
      expect(
        find.text(SitePages.home.badge!),
        findsNothing,
        reason: 'once there, only sections near the view stay built',
      );
    });
  });

  group('Page scrolling', () {
    Future<void> scroll(
      WidgetTester tester,
      PointerDeviceKind kind,
      double dy,
    ) async {
      final pointer = TestPointer(1, kind)
        ..hover(tester.getCenter(_pageScrollable));
      await tester.sendEventToBinding(pointer.scroll(Offset(0, dy)));
    }

    testWidgets('a mouse-wheel notch glides rather than jumps', (tester) async {
      await _openPage(tester, '/editor');
      await scroll(tester, PointerDeviceKind.mouse, 100);
      expect(_pagePosition(tester).pixels, 0, reason: 'not before a frame');

      await tester.pump();
      final first = _pagePosition(tester).pixels;
      expect(first, inExclusiveRange(0, 60), reason: 'on its way');

      // A second notch mid-glide adds to where it is heading.
      await scroll(tester, PointerDeviceKind.mouse, 100);
      await tester.pump(const Duration(milliseconds: 16));
      expect(_pagePosition(tester).pixels, greaterThan(first));

      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump();
      expect(_pagePosition(tester).pixels, 200);
    });

    testWidgets('a trackpad scrolls at once, as before', (tester) async {
      await _openPage(tester, '/editor');
      await scroll(tester, PointerDeviceKind.trackpad, 100);
      expect(_pagePosition(tester).pixels, 100);
    });

    testWidgets('Page Down scrolls a desktop page with nothing focused', (
      tester,
    ) async {
      // Off mobile, scroll views don't use the route's PrimaryScrollController,
      // which is what the keys fall back to.
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      try {
        await _openPage(tester, '/editor');
        await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
        await tester.pump(); // The scroll's animation starts...
        await tester.pump(const Duration(milliseconds: 300)); // ...and ends.
        expect(_pagePosition(tester).pixels, greaterThan(300));
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });
  });

  group('Selecting text', () {
    /// Clicks the middle of [finder] with a mouse.
    Future<void> click(WidgetTester tester, Finder finder) async {
      final gesture = await tester.startGesture(
        tester.getCenter(finder),
        kind: PointerDeviceKind.mouse,
      );
      await gesture.up();
      await tester.pump();
    }

    Future<void> withControl(
      WidgetTester tester,
      LogicalKeyboardKey key,
    ) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(key);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();
    }

    testWidgets('a page\'s text selects and copies', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      String? copied;
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      });
      try {
        await _openPage(tester, '/editor');
        await click(tester, find.text(SitePages.editor.heading));
        await withControl(tester, LogicalKeyboardKey.keyA);
        await withControl(tester, LogicalKeyboardKey.keyC);
        expect(copied, contains(SitePages.editor.heading));
        expect(copied, contains(SitePages.editor.lede));
      } finally {
        messenger.setMockMethodCallHandler(SystemChannels.platform, null);
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets('the keys still scroll the page after a click on its text', (
      tester,
    ) async {
      // The click focuses the selection area, not the page.
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      try {
        await _openPage(tester, '/editor');
        await click(tester, find.text(SitePages.editor.heading));
        await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(_pagePosition(tester).pixels, greaterThan(300));
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets('buttons in selectable text still click', (tester) async {
      await _openPage(tester, '/');
      await tester.tap(find.text('Get started'));
      final installation = DocsIndex.byId('installation');
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.text(installation.summary), findsOneWidget);
    });
  });

  group('Templates', () {
    testWidgets('shows each template, and a thumbnail picks its picture', (
      tester,
    ) async {
      await _openPage(tester, '/templates');
      expect(find.text(SitePages.templates.heading), findsOneWidget);
      final [first, second, ...] = SitePages.projectTemplates;
      // Its name is on the picker's card and over the template.
      expect(find.text(first.name), findsNWidgets(2));
      expect(find.text(first.tagline), findsOneWidget);
      expect(find.text(first.shots[0].alt), findsOneWidget);
      // Below the picker, under the first screen: built, but off it.
      final thumb = find.bySemanticsLabel(first.shots[1].alt);
      await tester.scrollUntilVisible(
        thumb.hitTestable(),
        300,
        scrollable: _pageScrollable,
      );
      await tester.tap(thumb);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text(first.shots[1].alt), findsOneWidget);
      expect(find.text(first.shots[0].alt), findsNothing);
      // The page builds its sections as they scroll into view.
      await tester.scrollUntilVisible(
        find.text(second.tagline),
        400,
        scrollable: _pageScrollable,
      );
      expect(find.text(second.tagline), findsOneWidget);
    });

    // The last template is screens below the picker, further than the page
    // builds ahead of the view.
    testWidgets('the picker has a card for each and glides to it', (
      tester,
    ) async {
      await _openPage(tester, '/templates');
      for (final s in SitePages.projectTemplates) {
        expect(find.bySemanticsLabel('${s.name}: ${s.kind}'), findsOneWidget);
      }
      final last = SitePages.projectTemplates.last;
      final tagline = find.text(last.tagline);
      expect(tagline, findsNothing, reason: 'not built yet');

      await tester.tap(find.bySemanticsLabel('${last.name}: ${last.kind}'));
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(tagline, findsOneWidget);
      final top = tester.getTopLeft(tagline).dy;
      expect(top, inInclusiveRange(68, 450), reason: 'near the top');
      expect(
        find.text(SitePages.templates.heading),
        findsNothing,
        reason: 'once there, only sections near the view stay built',
      );
    });

    testWidgets('the nav bar fits every desktop width', (tester) async {
      tester.view.physicalSize = const Size(900, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final router = AppRouter();
      await tester.pumpWidget(
        BlocProvider(
          create: (_) => ThemeCubit(),
          child: MaterialApp.router(
            theme: AppTheme.dark,
            routerConfig: router.config(),
          ),
        ),
      );
      await router.navigatePath('/templates');
      await tester.pump(const Duration(milliseconds: 500));
      const roomy = AppNavBar.roomyWidth;
      // Either side of where the GitHub button comes back. A Row that
      // overflows reports it as an exception.
      for (final width in [900.0, roomy - 1, roomy, 1100.0]) {
        tester.view.physicalSize = Size(width, 700);
        await tester.pump();
        expect(tester.takeException(), isNull, reason: '$width');
        expect(
          find.byTooltip('GitHub'),
          width >= roomy ? findsOneWidget : findsNothing,
          reason: '$width',
        );
      }
    });
  });

  group('Moving around', () {
    /// Pumps frames until [finder] finds something (navigation takes a few).
    Future<void> pumpUntilFound(WidgetTester tester, Finder finder) async {
      for (var i = 0; i < 10 && finder.evaluate().isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(finder, findsOneWidget);
    }

    /// Lets a page transition start and run to its end.
    Future<void> finishTransition(WidgetTester tester) async {
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump(const Duration(milliseconds: 500));
    }

    testWidgets('a page rises in over the last, and going back reveals it', (
      tester,
    ) async {
      final router = await _openPage(tester, '/editor');
      final editor = find.text(SitePages.editor.heading);
      final cli = find.text(SitePages.cli.heading);
      expect(editor, findsOneWidget);

      unawaited(router.navigatePath('/cli'));
      await pumpUntilFound(tester, cli);
      await finishTransition(tester);
      expect(cli, findsOneWidget);
      expect(editor, findsNothing, reason: 'the page below is hidden');

      // The editor is still below, so this goes back to it.
      unawaited(router.navigatePath('/editor'));
      await pumpUntilFound(tester, editor);
      await finishTransition(tester);
      expect(editor, findsOneWidget);
      expect(cli, findsNothing);
    });

    testWidgets('a docs page replaces the last one in place', (tester) async {
      final [first, second, ...] = DocsIndex.pages;
      final router = await _openPage(tester, '/docs/${first.id}');
      expect(find.text(first.summary), findsOneWidget);

      unawaited(router.navigatePath('/docs/${second.id}'));
      await pumpUntilFound(tester, find.text(second.summary));
      expect(find.text(first.summary), findsNothing, reason: 'never both');
      await finishTransition(tester);
      expect(find.text(second.summary), findsOneWidget);
    });
  });

  group('Theme', () {
    test('the dark palette keeps the brand coral', () {
      expect(AppPalette.dark.accent, const Color(0xFFF5746F));
      expect(AppPalette.dark.isDark, isTrue);
      expect(AppPalette.light.isDark, isFalse);
    });

    test('both themes carry their palette', () {
      expect(AppTheme.dark.extension<AppPalette>(), AppPalette.dark);
      expect(AppTheme.light.extension<AppPalette>(), AppPalette.light);
    });

    test('ThemeCubit starts dark and toggles', () {
      final cubit = ThemeCubit();
      expect(cubit.state, ThemeMode.dark);
      cubit.toggle();
      expect(cubit.state, ThemeMode.light);
      cubit.toggle();
      expect(cubit.state, ThemeMode.dark);
      cubit.close();
    });
  });
}
