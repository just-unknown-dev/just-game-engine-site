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

/// A project template: a whole game on the engine to start from, on GitHub.
final class SiteTemplate {
  const SiteTemplate({
    required this.id,
    required this.name,
    required this.repo,
    required this.kind,
    required this.tagline,
    required this.description,
    required this.highlights,
    required this.tags,
    required this.platforms,
    required this.shots,
  });

  /// A short key, for analytics and the page's anchors.
  final String id;
  final String name;

  /// Its repository on GitHub.
  final String repo;

  /// What kind of game it is, in a few words.
  final String kind;

  /// One sentence on what it is.
  final String tagline;

  /// A few more on what is in its levels.
  final String description;

  /// What it shows of the engine and the editor, a line each.
  final List<String> highlights;

  /// Short facts: 2D or 3D, players, the input it takes.
  final List<String> tags;

  /// Where it is known to build and run.
  final String platforms;

  /// Pictures of it, all one shape near 16:9 (the picker and thumbnails crop
  /// them to 16:9); the first is its poster.
  final List<SiteImage> shots;

  SiteImage get poster => shots.first;

  /// The shell commands that start a game from it.
  String get getStarted =>
      'git clone $repo my_game\n'
      'cd my_game\n'
      'just game run --editor';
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
    badge: 'New: Just Game Engine 2.3 is out',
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
        'Every part of Just Game Engine 2.3: the ECS world, scenes, saved '
        'games, 2D and 3D rendering, sprites, skeletons, physics, AI, '
        'missions, maps, multiplayer, input, audio and the tools.',
    eyebrow: 'Features',
    heading: 'Every part of Just Game Engine 2.3.',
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
        'materials, weather, particle effects, a profiler and play-testing, '
        'with none of it in a release build.',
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
      'A 2D level at night in the editor: a coin picked in the scene tree, '
          'moved with the gizmo, inside the game camera\'s frame.',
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
        'that hold no editor code, and bring AI assistants the docs.',
    badge:
        'just_core_cli ${Versions.coreCli}  ·  '
        'just_game_engine_cli ${Versions.gameCli}',
    heading: 'Create, run and ship games from one command line.',
    lede:
        'just is the Just ecosystem\'s command-line tool. Its game plugin '
        'brings what the engine needs: run the game and its editor on the '
        'Flutter the project pins, build releases that provably hold no '
        'editor, cook textures for each platform, manage scenes, keep '
        'packages and saved files current, and give your AI assistant the '
        'engine\'s docs and the level you have open.',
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

  /// For the 3D templates, until they move to engine 2.3 on GitHub.
  static const _noWebYet =
      'Not the web yet: 3D in the browser came with engine 2.3, and this '
      'template is still on an earlier release.';

  static const templates = PageCopy(
    path: '/templates',
    title: 'Templates · $name',
    description:
        'Project templates for Just Game Engine: 2D and 3D platformers, '
        'third- and first-person 3D games, and top-down and 3D racing. Each '
        'is a whole game with its levels, the level editor and release '
        'checks, open source on GitHub.',
    eyebrow: 'Templates',
    heading: 'Start from a game that already plays.',
    lede:
        'Each template is a whole Flutter game on the engine: levels made '
        'in the editor, controls in a file, sounds, a HUD and menus, and a '
        'release build checked to hold no editor. Clone one, run it with '
        'the editor, and turn it into yours.',
    note:
        'Open source on GitHub  ·  The editor runs on Windows, macOS and '
        'Linux  ·  Without just: flutter run -t lib/main_editor.dart',
  );

  /// The games on the Templates page, in its order.
  static const projectTemplates = [
    SiteTemplate(
      id: '2d-platformer',
      name: '2D Platformer',
      repo: Links.platformer2dTemplateRepo,
      kind: '2D platformer  ·  Pixel art',
      tagline:
          'A pixel-art platformer with two levels, a fox to run them and room '
          'for four players.',
      description:
          'Pip the fox double-jumps and stomps through Mossfall Ruins, from a '
          'meadow over a river and a mill, through a crystal cave and past '
          'the ruins\' stone guardians to a shrine on the summit. Then '
          'Tidewrack Cove, a sea cove at sunset whose crabs, tentacles, '
          'jellyfish and dock crane all move on 2D skeletons.',
      highlights: [
        'A character controller with coyote time, jump buffering, variable '
            'jump height and slopes, tuned in the inspector while it runs.',
        'The Level Designer and the Level Map: terrain tiles, slopes, '
            'one-way, crumbling and moving platforms, springs, spikes and '
            'prefabs.',
        '2D lights that cast shadows on normal-mapped rock, materials that '
            'wave, scroll and shine, parallax and particles.',
        '2D skeletons from Rig Studio: foot placement, IK, spring bones, '
            'look-at, hitboxes and ragdolls.',
        'Timelines for camera cuts and the evening coming on, camera zones, '
            'and sounds heard where they happen.',
        'A HUD, pause and controls menus as UI files, and players who join '
            'from a gamepad and rebind their own keys.',
      ],
      tags: ['2D', '2 levels', '1 to 4 players', 'Gamepad', 'Touch'],
      platforms:
          'Windows, Android and the web are verified building. iOS, macOS '
          'and Linux are expected to work.',
      shots: [
        SiteImage(
          'assets/screenshots/template_2d_platformer_ruins.webp',
          'Mossfall Ruins: Pip the fox comes out of the crystal cave into the '
              'ruins, under parallax mountains, with a stone guardian ahead.',
          width: 1920,
          height: 1080,
        ),
        SiteImage(
          'assets/screenshots/template_2d_platformer_cave.webp',
          'The crystal cave: crystals and lanterns light the rock, with '
              'coins over a crumbling bridge and spikes below.',
          width: 1920,
          height: 1080,
        ),
        SiteImage(
          'assets/screenshots/template_2d_platformer_cove.webp',
          'Tidewrack Cove at sunset: gulls on the dock, and a crane whose '
              'arm is a two-bone IK on a 2D skeleton.',
          width: 1920,
          height: 1080,
        ),
      ],
    ),
    SiteTemplate(
      id: '3d-platformer',
      name: '3D Platformer',
      repo: Links.platformer3dTemplateRepo,
      kind: '2.5D platformer  ·  3D',
      tagline:
          'A side-scroller in 3D across a sunset canyon, with the engine\'s '
          'default character and room for four players.',
      description:
          'Skyreach Canyon runs over gaps, moving platforms and a jump pad, '
          'across a rope bridge, through an arena of three fighters, and up '
          'a ramp and stepping stones to a crystal shrine on the summit. '
          'Players come back to the last checkpoint they reached, and the '
          'first to the shrine wins.',
      highlights: [
        'The third-person kit made a side-scroller: a lane the players keep '
            'to, a side camera the mouse turns a little either way, and '
            'stomps.',
        'The World Builder: blockout shapes, a ramp swept along a spline, a '
            'platform riding a route, stepping stones from a mesh library, '
            'and a terrain with trees and rocks scattered on it.',
        'Jolt physics: crates that tumble, a rope bridge of planks on hinge '
            'joints that sags as you cross, a lift and a jump pad.',
        'Fighters with the player\'s own punch and kick chains, who dodge, '
            'flinch and fall as ragdolls, and a villager who waves.',
        'Materials laid on from the world so blocks show no seams, a low sun '
            'with shadows, torches, fog, and bloom on the crystals.',
        'A timeline that cuts to the shrine as you arrive, 3D sound heard '
            'from the camera, and players who join from a gamepad.',
      ],
      tags: ['2.5D', 'Jolt physics', '1 to 4 players', 'Gamepad', 'Touch'],
      platforms:
          'Windows is verified building and running the level. macOS, iOS and '
          'Linux are expected to work, and Android needs a phone with Vulkan. '
          '$_noWebYet',
      shots: [
        SiteImage(
          'assets/screenshots/template_3d_platformer_bridge.webp',
          'Skyreach Canyon: the player crosses a rope bridge of planks on '
              'hinge joints, under coins, with a jump pad behind.',
          width: 1920,
          height: 1080,
        ),
        SiteImage(
          'assets/screenshots/template_3d_platformer_climb.webp',
          'The climb: a ramp swept along a spline, coins rising with it, '
              'toward stepping stones and a crystal.',
          width: 1920,
          height: 1080,
        ),
        SiteImage(
          'assets/screenshots/template_3d_platformer_arena.webp',
          'The arena: fighters with the player\'s own punches and kicks, '
              'between torches that light the ground.',
          width: 1920,
          height: 1080,
        ),
      ],
    ),
    SiteTemplate(
      id: 'third-person',
      name: 'Third Person',
      repo: Links.thirdPersonTemplateRepo,
      kind: '3D third-person  ·  Action',
      tagline:
          'A 3D game to run, jump, fight and collect coins in, with the '
          'engine\'s default character.',
      description:
          'The player runs, crouches and jumps across steps, a moving lift '
          'and an island, and punches and kicks in five-strike combos. Two '
          'NPCs wander and wave; three enemies chase, strike, dodge and go '
          'down as ragdolls. Behind the start is a garden of 3D shapes, and '
          'to the east a corner built with the World Builder.',
      highlights: [
        '3D graphics on Flutter GPU, with lights, sky, fog and shadows, and '
            '3D physics on Jolt: a character that climbs steps and rides the '
            'lift.',
        'The third-person kit: camera-relative movement, a buffered jump, '
            'an orbit camera that stays out of walls, and combat combos.',
        'The World Builder kit: terrain, scatter, splines and grid tiles, '
            'each solid through a matching collider.',
        'An animator graph that blends by speed, a wave on a masked arm '
            'layer, foot placement, look-at and ragdolls.',
        'Material variants, a day that turns to night, and 3D sound with '
            'distance, doppler and muffling.',
        'Keyboard and mouse, gamepad, and on-screen controls on a touch '
            'screen.',
      ],
      tags: ['3D', 'Jolt physics', 'Combat', 'Gamepad', 'Touch'],
      platforms:
          'Windows and Android are tested: about 110 to 120 FPS on a Pixel '
          '8. $_noWebYet',
      shots: [
        SiteImage(
          'assets/screenshots/jge_3d_third_person.webp',
          'The training arena: the engine\'s default character in the ring, '
              'with PBR materials, shadows, point lights, sky and fog.',
        ),
        SiteImage(
          'assets/screenshots/jge_3d_arena.webp',
          'The training arena from above: the jump pads, the ring, the '
              'glass tower and the exhibits.',
        ),
        SiteImage(
          'assets/screenshots/template_third_person_editor.webp',
          'The arena open in the editor: scene tree, a 3D gizmo, the game '
              'camera\'s preview and the template\'s materials.',
        ),
      ],
    ),
    SiteTemplate(
      id: 'first-person',
      name: 'First Person',
      repo: Links.firstPersonTemplateRepo,
      kind: '3D first-person  ·  Action',
      tagline:
          'A training course to run, slide, climb, carry, punch and shoot '
          'through, seeing your own hands, legs and shadow.',
      description:
          'Ahead of the start are a wall to vault, a ledge to climb, a tunnel '
          'to slide through and a gate whose switch opens the shooting range. '
          'To the left, a yard of crates and balls and a room with a pistol '
          'on its table; to the right, a tower with an 8 m ladder and three '
          'sparring dummies on a deck.',
      highlights: [
        'The first-person kit: sprint on stamina, crouch, slide, climb '
            'ledges, vault walls, go up ladders, lean round corners, with '
            'footsteps by what is underfoot.',
        'Hands in the engine\'s viewmodel layer, drawn over the world with '
            'a lens of their own, so they never sink into a wall.',
        'The whole character under the camera: look down to see your legs, '
            'and a copy drawn only into the shadows casts the figure\'s '
            'shadow.',
        'A camera that bobs in step with the feet, dips on landing, tilts '
            'into strafes, widens at a sprint and kicks with recoil.',
        'Doors, switches and pickups, crates and balls to carry and throw, '
            'fists, and a pistol with sights, spread, recoil and reloads.',
        'Dummies that flinch, fall as ragdolls and get up, and range '
            'targets that drop when shot and stand again.',
      ],
      tags: ['3D', 'Jolt physics', 'Combat', 'Gamepad', 'Touch'],
      platforms:
          'Windows is tested. Android, iOS, macOS and Linux build from the '
          'same code but are not tried yet. $_noWebYet',
      shots: [
        SiteImage(
          'assets/screenshots/template_first_person_dummies.webp',
          'The sparring deck: three dummies in their guard, faced with the '
              'pistol from the room\'s table.',
          width: 1264,
          height: 681,
        ),
        SiteImage(
          'assets/screenshots/template_first_person_course.webp',
          'The start of the course: bare fists, crates to carry, and the '
              'tower with its 8 m ladder.',
          width: 1264,
          height: 681,
        ),
        SiteImage(
          'assets/screenshots/template_first_person_body.webp',
          'Looking down: the player\'s hands and legs, and the whole '
              'figure\'s shadow on the ground.',
          width: 1264,
          height: 681,
        ),
      ],
    ),
    SiteTemplate(
      id: '2d-racing',
      name: '2D Racing',
      repo: Links.racing2dTemplateRepo,
      kind: '2D racing  ·  Top-down',
      tagline:
          'A top-down racer: three laps against three computer cars, or a '
          'time trial against the ghost of your best lap.',
      description:
          'Coral Bay is 742 m of road past a grandstand, down a long '
          'right-hander and round an infield hairpin, with kerbs, gravel, '
          'grass and a tyre wall. Cars bump off the walls and each other, '
          'and the hand brake held through a corner swings the car round '
          'and charges a mini-turbo.',
      highlights: [
        'Cars on Box2D with top-down handling: an engine that pulls hardest '
            'from a standstill, tyres that pull a slide straight, and less '
            'grip on the grass.',
        'The racing kit: a countdown, laps and places, the wrong way, the '
            'flag, and a car stuck or lost put back on the road.',
        'Computer drivers who keep their own lane, take the inside of '
            'corners, overtake and brake for what is coming, each at its '
            'own skill.',
        'A ghost of your best lap, raced beside you and kept on the device '
            'for next time.',
        'A camera that looks ahead as the car speeds up, and can turn with '
            'it; a HUD with the standings, lap times and a map.',
        'The racing line, the grid and the cars, placed in the editor and '
            'raced there with Play.',
      ],
      tags: ['2D', 'Box2D', 'Race or time trial', 'Gamepad', 'Touch'],
      platforms:
          'Windows is tested. Android, iOS, macOS, Linux and the web build '
          'from the same code but are not tried yet; on the web the physics '
          'runs in pure Dart.',
      shots: [
        SiteImage(
          'assets/screenshots/template_2d_racing_race.webp',
          'Coral Bay: the pack through the bends, with the standings, the '
              'lap time and a map of every car.',
          width: 1920,
          height: 1080,
        ),
        SiteImage(
          'assets/screenshots/template_2d_racing_grid.webp',
          'The countdown on the grid, below the grandstand.',
          width: 1920,
          height: 1080,
        ),
        SiteImage(
          'assets/screenshots/template_2d_racing_ghost.webp',
          'A time trial: the see-through ghost of the best lap, just '
              'ahead of the player\'s car.',
          width: 1920,
          height: 1080,
        ),
      ],
    ),
    SiteTemplate(
      id: '3d-racing',
      name: '3D Racing',
      repo: Links.racing3dTemplateRepo,
      kind: '3D racing  ·  Circuit',
      tagline:
          'A circuit racer on Jolt: three laps against four computer cars, '
          'or a time trial against the ghost of your best lap.',
      description:
          'Coral Bay is 1.24 km between two grandstands, through a fast '
          'right, a long sweeper, a slow left-hander and a run of four '
          'rights round the far end, with kerbs, grass, a concrete barrier '
          'and tyre stacks. Drive it from a chase camera, a far one or the '
          'bonnet, and look back.',
      highlights: [
        'Each car a prefab: a Jolt body with a wheeled vehicle (engine, '
            'gears, suspension, tyre grip, anti-roll) and its four wheels as '
            'child entities.',
        'Handling with a little more grip at the rear, so a car pushed too '
            'hard runs wide rather than spinning.',
        'The racing kit: a countdown, laps and places, the wrong way, the '
            'flag, and a car stuck, upside down or lost put back on the road.',
        'Computer drivers who hold their lane, overtake, brake for the '
            'corners ahead and back out when stuck.',
        'A ghost of your best lap kept on the device, and engines whose note '
            'follows their revs, heard from where each car is.',
        'Racing line points, grid slots, boost pads and TV cameras in the '
            'editor, and Play to race the open scene.',
      ],
      tags: ['3D', 'Jolt vehicles', 'Race or time trial', 'Gamepad', 'Touch'],
      platforms:
          'Windows is tested, and Android needs a phone with Vulkan. '
          '$_noWebYet',
      shots: [
        SiteImage(
          'assets/screenshots/template_3d_racing_grid.webp',
          'The start: the countdown under the gantry\'s lights, beside '
              'the grandstand.',
          width: 1920,
          height: 1080,
        ),
        SiteImage(
          'assets/screenshots/template_3d_racing_chase.webp',
          'The chase camera into a bend, with the place, the standings '
              'and the lap times.',
          width: 1920,
          height: 1080,
        ),
        SiteImage(
          'assets/screenshots/template_3d_racing_bonnet.webp',
          'From the bonnet, at speed along the kerbs.',
          width: 1920,
          height: 1080,
        ),
      ],
    ),
  ];

  /// The Templates page's section on what they share.
  static const templatesShared = SectionCopy(
    eyebrow: 'In every template',
    title: 'Built the way your game will be.',
    subtitle:
        'The templates share one layout, so what you learn in one carries '
        'over to the others.',
  );

  /// What every template has, as (title, text).
  static const templateBasics = [
    (
      'The editor, built in',
      'just game run --editor opens the game with the level editor over it. '
          'Play-test in place, and Stop puts every entity back as it was.',
    ),
    (
      'Levels are JSON',
      'Scenes live in assets/scenes/, in the order scenes.json gives, and '
          'the game loads the same files. There is no generated code.',
    ),
    (
      'No editor in a release',
      'lib/main.dart never imports the editor, tests keep it that way, and '
          'just game build checks the release build itself.',
    ),
    (
      'Controls in a file',
      'assets/input/game.input.json binds the actions to keys, gamepad '
          'buttons and sticks, and the on-screen controls.',
    ),
    (
      'Made by tools',
      'The levels, the sounds and most of the art are written by the tools '
          'in tool/, as the editor saves them. Edit in the editor, or change '
          'a tool and run it again.',
    ),
    (
      'Kits from the Asset Store',
      'Kits are Asset Store items, recorded in just_store.lock.json. They '
          'add their components to the engine and their tools to the editor.',
    ),
  ];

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
  static const fixed = [home, features, editor, cli, templates, roadmap];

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
    SiteLink('Templates', '/templates'),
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
        SiteLink('Templates', '/templates'),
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
