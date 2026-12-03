import 'package:just_web_shell/just_web_shell.dart';

import 'docs/docs_index.dart';
import 'site.dart';

/// A link: [label] going to [href], a path on this site or a full URL.
final class SiteLink {
  const SiteLink(this.label, this.href, {this.primary = false});

  final String label;
  final String href;

  /// Drawn as the filled button among several.
  final bool primary;

  bool get isExternal => !href.startsWith('/');
}

/// A picture on a page: its asset key and what it shows.
final class SiteImage {
  const SiteImage(this.asset, this.alt, {this.width = 1600, this.height = 900});

  /// The Flutter asset key (`assets/screenshots/…`); the web build serves it
  /// at `/assets/<key>`.
  final String asset;
  final String alt;
  final int width;
  final int height;

  String get url => '/assets/$asset';
}

/// [seconds] as `m:ss`.
String clockTime(int seconds) =>
    '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

/// A chapter of a [SiteVideo]: where it starts, in seconds, and its name.
final class VideoChapter {
  const VideoChapter(this.start, this.title);

  final int start;
  final String title;
}

/// A YouTube video: what the page shows before it plays (the [thumbnail],
/// served by this site) and what its structured data says.
final class SiteVideo {
  const SiteVideo({
    required this.id,
    required this.title,
    required this.description,
    required this.seconds,
    required this.uploaded,
    required this.thumbnail,
    this.chapters = const [],
  });

  /// The YouTube video id.
  final String id;
  final String title;
  final String description;

  /// Its length.
  final int seconds;

  /// When YouTube published it, ISO 8601 with its offset.
  final String uploaded;
  final SiteImage thumbnail;
  final List<VideoChapter> chapters;

  String get watchUrl => 'https://www.youtube.com/watch?v=$id';

  /// The video on YouTube, from [start] seconds.
  String watchAt(int start) => start == 0 ? watchUrl : '$watchUrl&t=${start}s';

  String get embedUrl => 'https://www.youtube.com/embed/$id';

  /// The privacy-enhanced player (no cookies until it plays), starting at
  /// once from [start] seconds.
  String playerUrl({int start = 0}) =>
      'https://www.youtube-nocookie.com/embed/$id?autoplay=1&rel=0'
      '&playsinline=1${start > 0 ? '&start=$start' : ''}';

  /// Its length as `m:ss`.
  String get length => clockTime(seconds);

  /// Its length as ISO 8601, `PT1M31S`.
  String get isoDuration => 'PT${seconds ~/ 60}M${seconds % 60}S';
}

/// A game made with the engine that plays in the browser: what the page
/// shows before it plays (its [poster] and [icon], served by this site)
/// and where it runs.
final class SiteGame {
  const SiteGame({
    required this.id,
    required this.name,
    required this.url,
    required this.genre,
    required this.tagline,
    required this.description,
    required this.controls,
    required this.tags,
    required this.poster,
    required this.icon,
  });

  /// A short key, for analytics.
  final String id;
  final String name;

  /// Where the game runs, full screen.
  final String url;

  /// What kind of game it is, in a few words.
  final String genre;

  /// One sentence on what the player does.
  final String tagline;

  /// A few more sentences on what is in it.
  final String description;

  /// The keyboard and mouse controls, in one line.
  final String controls;

  /// Short facts: genre words, players, the input it takes.
  final List<String> tags;

  /// A 16:9 picture of the game being played.
  final SiteImage poster;

  /// The game's square pixel-art icon (an asset key).
  final String icon;
}

/// A page's `<head>` and opening words. The page's Flutter view draws its
/// hero from these, the router titles the tab with [title], and the static
/// page builder (`lib/site_builder/`) writes the same words into the HTML a
/// visitor sees before Flutter starts, so the two never disagree.
final class PageCopy {
  const PageCopy({
    required this.path,
    required this.title,
    required this.description,
    required this.heading,
    required this.lede,
    this.badge,
    this.eyebrow,
    this.note,
    this.command,
    this.image,
    this.actions = const [],
  });

  /// Where it lives; also its canonical URL's path.
  final String path;

  /// The document title.
  final String title;

  /// The meta description: what a search result shows under the title.
  final String description;

  /// The `<h1>`.
  final String heading;

  /// The paragraph under it.
  final String lede;

  /// The pill above the heading.
  final String? badge;

  /// The small label above the heading.
  final String? eyebrow;

  /// The small print under the actions.
  final String? note;

  /// A shell command shown in the hero.
  final String? command;

  /// The hero's picture.
  final SiteImage? image;

  final List<SiteLink> actions;
}

/// A section's heading: the small [eyebrow], the [title] and the line
/// under it.
final class SectionCopy {
  const SectionCopy({
    required this.eyebrow,
    required this.title,
    this.subtitle,
  });

  final String eyebrow;
  final String title;
  final String? subtitle;
}

/// Every page of the site, its words and its place in the navigation.
abstract final class SitePages {
  static const name = 'Just Game Engine';

  static const tagline =
      'A Flutter game engine that thinks in systems. '
      'Engine, editor and CLI, open source.';

  static const copyright =
      'Just Unknown. Just Game Engine and the just_* packages are '
      'BSD-3-Clause licensed.';

  /// [page]'s document title.
  static String titled(String page) => '$page · $name';

  static const _description =
      'Just Game Engine is an open-source Flutter game engine built on ECS, '
      'with opt-in 3D graphics and physics, a level editor that runs inside '
      'your game, and the just CLI.';

  static const _heading = 'A Flutter game engine that thinks in systems.';

  /// The site's address, share picture and publisher, for every page's
  /// `<head>` and JSON-LD (just_web_shell).
  static const identity = SiteIdentity(
    name: name,
    baseUrl: Links.site,
    description: _description,
    image: ShareImage('/og/default.png', alt: '$name: $_heading'),
    publisherId: '${Links.company}/#organization',
  );

  static const home = PageCopy(
    path: '/',
    title: 'Just Game Engine · A Flutter game engine',
    description: _description,
    badge: 'New: Just Game Engine 2.1 is out',
    eyebrow: name,
    heading: _heading,
    lede:
        'Entities, components and systems on a fixed-step core. Build in '
        '2D, turn on 3D graphics and physics when you need them, and edit '
        'your levels inside the running game.',
    note:
        'Flutter ${Versions.flutterSeries} (${Versions.flutter}+)  ·  '
        'Android, iOS, Windows, macOS, Linux and the web  ·  BSD-3',
    actions: [
      SiteLink('Get started', '/docs/installation', primary: true),
      SiteLink('Tour the editor', '/editor'),
      SiteLink('GitHub', Links.engineRepo),
    ],
  );

  /// The 2.0 release trailer, on the home page.
  static const trailer = SiteVideo(
    id: 'etwQGgUDkkk',
    title: 'Just Game Engine 2.0 is out: 2D and 3D games in Flutter',
    description:
        'Just Game Engine 2.0 is out. It\'s a Flutter game engine that thinks '
        'in systems: build in 2D, turn on 3D when you need it, and edit your '
        'levels inside the running game. Every engine shot in this trailer '
        'was captured in the engine itself, frame by frame, and the editor '
        'shots are the real editor.',
    seconds: 90,
    uploaded: '2026-11-08T00:09:50-08:00',
    thumbnail: SiteImage(
      'assets/screenshots/jge_2_0_trailer.webp',
      'The Just Game Engine 2.0 trailer: "2.0, out now, 2D + 3D games in '
          'Flutter", beside a 3D fighter in a training arena and a 2D bamboo '
          'forest level.',
      width: 1280,
      height: 720,
    ),
    chapters: [
      VideoChapter(0, 'Intro'),
      VideoChapter(16, 'Build in 2D'),
      VideoChapter(32, 'Turn on 3D'),
      VideoChapter(48, 'The editor'),
      VideoChapter(64, 'Feature montage'),
      VideoChapter(76, 'Get started'),
    ],
  );

  /// The home page's trailer section.
  static const homeTrailer = SectionCopy(
    eyebrow: 'Trailer',
    title: 'Just Game Engine 2.0 in a minute and a half.',
    subtitle:
        'Every engine shot was captured in the engine itself, frame by '
        'frame, and the editor shots are the real editor.',
  );

  /// The games on the home page, playable in place.
  static const games = [
    SiteGame(
      id: 'dustline',
      name: 'Dustline',
      url: 'https://dustline.play.justunknown.com/',
      genre: 'Twin-stick roguelite shooter',
      tagline:
          'Shoot your way down three floors of locked rooms with a drone at '
          'your shoulder.',
      description:
          'Crack chests, swap guns, spend scrap at the Skull Merchant and '
          'take down the Electrocutioner. Up to four players on one screen: '
          'more join from a gamepad.',
      controls:
          'WASD to move, the mouse to aim and fire, Space to dash, E to use, '
          'Q to swap guns.',
      tags: ['Top-down', 'Roguelite', '1 to 4 players', 'Gamepad'],
      poster: SiteImage(
        'assets/screenshots/game_dustline.webp',
        'Dustline: the hero faces the Electrocutioner and its lightning on '
            'floor 3, Static Fields.',
        width: 1920,
        height: 1080,
      ),
      icon: 'assets/icons/game_dustline.png',
    ),
    SiteGame(
      id: 'hovercourier',
      name: 'Hover Courier',
      url: 'https://hovercourier.play.justunknown.com/',
      genre: 'Arcade delivery racer',
      tagline:
          'Ride a hover-bike across a snowy town and deliver parcels against '
          'the clock.',
      description:
          'Drift through the streets of Rimeford to fill the boost tank, '
          'take the frozen river as a shortcut, and run twelve set routes or '
          'an endless rush shift.',
      controls: 'WASD to steer, Space to drift, Shift to boost, Esc to pause.',
      tags: ['Top-down', 'Arcade', '12 routes', 'Gamepad'],
      poster: SiteImage(
        'assets/screenshots/game_hovercourier.webp',
        'Hover Courier: the courier\'s hover-bike picks up a parcel of '
            'tomatoes in the snowy streets of Rimeford during Rush Hour.',
        width: 1920,
        height: 1080,
      ),
      icon: 'assets/icons/game_hovercourier.png',
    ),
    SiteGame(
      id: 'outpost',
      name: 'Outpost',
      url: 'https://outpost.play.justunknown.com/',
      genre: 'Isometric colony builder',
      tagline:
          'Build a robot-run outpost by day. Hold off giant bug raids for '
          'twelve nights.',
      description:
          'Robots salvage a wrecked colony ship, farm and build, while '
          'settlers crew the towers and the diner. The raids grow every '
          'night, and the twelfth brings the Brood Queen.',
      controls:
          'Drag or WASD to look around, the wheel to zoom, click to place, '
          '1 to 7 to pick a building, Space to stop time.',
      tags: ['Isometric', 'Colony builder', '12 nights', 'Gamepad'],
      poster: SiteImage(
        'assets/screenshots/game_outpost.webp',
        'Outpost at dusk: lit buildings and lookout towers on a dusty '
            'plateau, with robots, settlers and the build bar below.',
        width: 1920,
        height: 1080,
      ),
      icon: 'assets/icons/game_outpost.png',
    ),
  ];

  /// The home page's games section.
  static const homeGames = SectionCopy(
    eyebrow: 'Made with Just Game Engine',
    title: 'Games you can play right here.',
    subtitle:
        'Sample games built on the engine, with pixel art from Penusbmic\'s '
        'STRANDED packs. Pick one and press play: it runs in your browser.',
  );

  /// The home page's list of engine areas.
  static const homeSubsystems = SectionCopy(
    eyebrow: 'Subsystems',
    title: 'Everything a game needs, nothing bolted on.',
    subtitle:
        'Each part is a set of components and systems in the same world, so '
        'they work together without glue code.',
  );

  static const features = PageCopy(
    path: '/features',
    title: 'Features · $name',
    description:
        'Every part of Just Game Engine 2.1: the ECS world, scenes, 2D and '
        '3D rendering, sprites, skeletons, particles, 2D and 3D physics, '
        'input, audio, localization, dialogue and the tools.',
    eyebrow: 'Features',
    heading: 'Every part of Just Game Engine 2.1.',
    lede:
        'Each area is a set of components and systems in one ECS world. '
        'Start with the default systems, add the rest as your game needs '
        'them, and opt into 3D.',
  );

  static const editor = PageCopy(
    path: '/editor',
    title: 'Level editor · $name',
    description:
        'just_game_engine_editor is a level editor that runs inside your '
        'Flutter game: scenes, levels, physics, cameras, timelines, '
        'materials, particle effects, decals and play-testing, with none of '
        'it in a release build.',
    badge:
        'just_game_engine_editor ${Versions.editor}  ·  '
        '${Versions.editorStage}',
    heading: 'A level editor that runs inside your game.',
    lede:
        'Start your game\'s editor entry point in a debug build, and the '
        'running game becomes the scene you edit. Scenes, levels, physics, '
        'cameras, timelines, materials and play-testing share one undo '
        'stack, and a release build holds none of it.',
    note:
        'Made for just_game_engine ${Versions.engine}  ·  Edits on Windows, '
        'macOS and Linux  ·  Press F1 to show or hide',
    image: SiteImage(
      'assets/screenshots/editor_2d_scene.webp',
      'The editor over a 2D level: scene tree, inspector, gizmo, game camera '
          'preview and the Assets dock.',
    ),
    actions: [
      SiteLink('Set it up', '/docs/editor', primary: true),
      SiteLink('GitHub', Links.editorRepo),
      SiteLink('pub.dev', Links.editorPub),
    ],
  );

  static const cli = PageCopy(
    path: '/cli',
    title: 'The just CLI · $name',
    description:
        'just is the command-line tool for Just Game Engine: create games '
        'on a pinned Flutter, run them with the level editor, build releases '
        'that hold no editor code, and serve the docs to AI assistants.',
    badge:
        'just_core_cli ${Versions.coreCli}  ·  '
        'just_game_engine_cli ${Versions.gameCli}',
    heading: 'Create, run and ship games from one command line.',
    lede:
        'just is the Just ecosystem\'s command-line tool. Its game plugin '
        'brings what the engine needs: run the game and its editor on the '
        'Flutter the project pins, build releases that provably hold no '
        'editor, manage scenes, keep packages and saved files current, and '
        'serve the engine\'s docs to your AI assistant.',
    command: 'dart pub global activate just_core_cli',
    note:
        'Prefer a binary? Download just and ju for Windows, macOS or Linux '
        'from the just_core_cli releases, or let its install.sh or '
        'install.ps1 do it. ju is the same tool, for machines where just is '
        'another program.',
    actions: [
      SiteLink('CLI guide', '/docs/cli', primary: true),
      SiteLink('GitHub', Links.gameCliRepo),
      SiteLink('pub.dev', Links.gameCliPub),
    ],
  );

  static const roadmap = PageCopy(
    path: '/roadmap',
    title: 'Roadmap · $name',
    description:
        'What has shipped in Just Game Engine, its level editor and the just '
        'CLI, with release dates, and what comes next.',
    eyebrow: 'Roadmap',
    heading: 'Where Just Game Engine is going.',
    lede:
        'Built from the changelogs of the engine, editor and CLI. Shipped '
        'items carry their release dates; the rest is work in progress or '
        'planned next.',
  );

  static const notFound = PageCopy(
    path: '/404',
    title: 'Page not found · $name',
    description:
        'There is no page at this address on the Just Game Engine '
        'site.',
    eyebrow: '404',
    heading: 'Page not found.',
    lede:
        'The page may have moved. The docs, the features and the roadmap '
        'are a click away.',
    actions: [
      SiteLink('Home', '/', primary: true),
      SiteLink('Docs', '/docs/introduction'),
    ],
  );

  /// The docs page [page].
  static PageCopy doc(DocPage page) => PageCopy(
    path: '/docs/${page.id}',
    title: titled('${page.title} docs'),
    description: page.summary,
    eyebrow: page.group,
    heading: page.title,
    lede: page.summary,
  );

  /// The pages with no parameters, in navigation order.
  static const fixed = [home, features, editor, cli, roadmap];

  /// Every page search engines should know: [fixed], then the docs.
  static List<PageCopy> get all => [
    ...fixed,
    for (final page in DocsIndex.pages) doc(page),
  ];

  /// The page at [path], or null when there is none. A 1.x docs id gives
  /// the page it moved to.
  static PageCopy? forPath(String path) {
    var p = path.split('?').first.split('#').first;
    if (p.length > 1 && p.endsWith('/')) p = p.substring(0, p.length - 1);
    if (p.isEmpty) p = '/';
    for (final page in fixed) {
      if (page.path == p) return page;
    }
    if (p == '/docs') return doc(DocsIndex.byId(DocsIndex.defaultId));
    if (p.startsWith('/docs/')) {
      final id = p.substring('/docs/'.length);
      final known =
          DocsIndex.pages.any((d) => d.id == id) ||
          DocsIndex.aliases.containsKey(id);
      return known ? doc(DocsIndex.byId(id)) : null;
    }
    return null;
  }
}

/// The links at the top and bottom of every page.
abstract final class SiteNav {
  /// The navigation bar, in order.
  static const main = [
    SiteLink('Features', '/features'),
    SiteLink('Editor', '/editor'),
    SiteLink('CLI', '/cli'),
    SiteLink('Docs', '/docs/introduction'),
    SiteLink('Roadmap', '/roadmap'),
    SiteLink('Forum', Links.forum),
  ];

  /// The footer's columns.
  static const footer = <(String, List<SiteLink>)>[
    (
      'Toolkit',
      [
        SiteLink('Features', '/features'),
        SiteLink('Editor', '/editor'),
        SiteLink('CLI', '/cli'),
        SiteLink('Documentation', '/docs/introduction'),
        SiteLink('Roadmap', '/roadmap'),
      ],
    ),
    (
      'Resources',
      [
        SiteLink('API reference', Links.apiReference),
        SiteLink('Migrating from 1.x', '/docs/migration'),
        SiteLink('Changelog', Links.engineChangelog),
        SiteLink('Live examples', Links.examples),
        SiteLink('llms.txt for AI tools', Links.llms),
        SiteLink('Packages on pub.dev', Links.publisher),
      ],
    ),
    (
      'Community',
      [
        SiteLink('Forum', Links.forum),
        SiteLink('GitHub', Links.org),
        SiteLink('Discord', Links.discord),
        SiteLink('YouTube', Links.youtube),
        SiteLink('Report an issue', Links.engineIssues),
        SiteLink('justunknown.com', Links.company),
      ],
    ),
  ];

  /// The version line under the footer's tagline.
  static const versions =
      'engine ${Versions.engine} · editor ${Versions.editor} · '
      'just ${Versions.coreCli}';
}
