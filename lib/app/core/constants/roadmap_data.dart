import 'site.dart';
import 'site_icon.dart';

enum RoadmapStatus {
  shipped('Shipped'),
  inProgress('In progress'),
  next('Next');

  const RoadmapStatus(this.label);
  final String label;
}

class RoadmapItem {
  const RoadmapItem({
    required this.title,
    required this.when,
    required this.description,
    required this.status,
    required this.icon,
    this.tags = const [],
    this.url,
  });

  final String title;

  /// A release date, or a rough "when" for work not yet released.
  final String when;
  final String description;
  final RoadmapStatus status;
  final SiteIcon icon;
  final List<String> tags;

  /// Where to read more: a changelog, a docs page.
  final String? url;
}

/// Built from the engine, editor and CLI changelogs, and the engine's known
/// limitations (MIGRATION.md) and ARCHITECTURE.md "Not yet". Newest first in
/// each group. A status with no items is not shown.
abstract final class RoadmapData {
  static const items = <RoadmapItem>[
    // ── Next ─────────────────────────────────────────────────────
    RoadmapItem(
      title: '3D renderer: incremental updates',
      when: 'Next',
      status: RoadmapStatus.next,
      icon: SiteIcon.viewInAr,
      description:
          'Today the 3D scene renderer re-adds every model instance when '
          'it rebuilds: fine at scene load, not for spawning many entities '
          'each frame. Local-space timeline tracks are also still to come.',
      tags: ['3D', 'Timelines'],
    ),
    RoadmapItem(
      title: 'Live sound controls',
      when: 'Next',
      status: RoadmapStatus.next,
      icon: SiteIcon.graphicEq,
      description:
          'Since 2.1, a sound effect\'s pitch and speed change while it '
          'plays (engine.sfx.setPitch and setSpeed). Its pan and loop still '
          'apply when it plays again: that waits on an update to '
          'just_audio_engine.',
      tags: ['Audio'],
    ),
    RoadmapItem(
      title: 'Native queries for bodies with mask 0',
      when: 'Next',
      status: RoadmapStatus.next,
      icon: SiteIcon.manageSearch,
      description:
          'On native Box2D, queries skip bodies whose collision mask is 0; '
          'the pure-Dart backend already finds them. Waits on an update to '
          'just_physics_engine.',
      tags: ['Physics'],
    ),
    // ── Shipped ──────────────────────────────────────────────────
    RoadmapItem(
      title: 'Just Game Engine 2.1',
      when: 'Nov 29, 2026',
      status: RoadmapStatus.shipped,
      icon: SiteIcon.directionsRun,
      description:
          'The animator gains layers, sub-state machines, conduits, state '
          'events and behaviours, actions (montages) and root motion. 3D '
          'skeletons get retargeting, IK, spring bones, face shapes and '
          'ragdolls, and 2D skeletons arrive. 3D worlds get levels of '
          'detail, HLOD, streaming, a floating origin, occlusion culling, '
          'decals, particle effects and wheeled vehicles. 2.0 scenes load '
          'as they are.',
      tags: ['Engine', 'Release'],
      url: Links.engineChangelog,
    ),
    RoadmapItem(
      title: 'Level editor 0.2',
      when: 'Nov 2026',
      status: RoadmapStatus.shipped,
      icon: SiteIcon.designServices,
      description:
          'just_game_engine_editor 0.2.0, for engine 2.1: particle effect '
          'and decal windows with live 3D previews, Stamp decal (K) in the '
          '3D designer, levels of detail for models, play-tests with even '
          'frame pacing, an Asset Store that offers only versions made for '
          'the project, and quicker selection in big levels.',
      tags: ['Editor', 'Release'],
      url: '/editor',
    ),
    RoadmapItem(
      title: 'just CLI 0.3',
      when: 'Nov 2026',
      status: RoadmapStatus.shipped,
      icon: SiteIcon.terminal,
      description:
          'The ${Versions.toolSet} tool and game sets bring engine 2.1.0 and '
          'editor 0.2.0. Store plugins leave the game set, since each now '
          'names the engine and editor it fits; game check and migrate read '
          'animator graph format 3; new projects\' VS Code settings use the '
          'pinned Flutter.',
      tags: ['CLI'],
      url: '/cli',
    ),
    RoadmapItem(
      title: 'Just Game Engine 2.0',
      when: 'Nov 7, 2026',
      status: RoadmapStatus.shipped,
      icon: SiteIcon.rocketLaunch,
      description:
          'The first stable 2.0. Every component and system is named by one '
          'rule (RigidBody2DComponent, Physics2DSystem), the APIs deprecated '
          'in the dev releases are gone, 2D joints take their anchors on '
          'both physics backends, streams follow their channel\'s volume, '
          'and the guides ship with the package. Scenes from any earlier '
          'version still load (scene format 11).',
      tags: ['Engine', 'Release'],
      url: '/docs/migration',
    ),
    RoadmapItem(
      title: 'Level editor 0.1',
      when: 'Nov 2026',
      status: RoadmapStatus.shipped,
      icon: SiteIcon.designServices,
      description:
          'just_game_engine_editor 0.1.0, the first release past dev, in '
          'Beta: the Asset Store built in, input action pickers in the '
          'inspector, a warning when it runs on another Flutter than the '
          'project pins, and safer saving, autosave and play-testing.',
      tags: ['Editor', 'Release'],
      url: '/editor',
    ),
    RoadmapItem(
      title: 'just CLI 0.2',
      when: 'Nov 2026',
      status: RoadmapStatus.shipped,
      icon: SiteIcon.terminal,
      description:
          'Projects pin their exact Flutter (just sdk, just flutter, just '
          'dart), just game mcp serves the engine\'s guides and API to AI '
          'assistants, output is in colour at a terminal, and the 2026.11 '
          'game set brings engine 2.0.0.',
      tags: ['CLI'],
      url: '/cli',
    ),
    RoadmapItem(
      title: 'Examples for 2.0',
      when: 'Nov 2026',
      status: RoadmapStatus.shipped,
      icon: SiteIcon.playCircle,
      description:
          'The live examples site runs on 2.0: the engine feature by '
          'feature, in the browser.',
      tags: ['Examples', 'Docs'],
      url: Links.examples,
    ),
    RoadmapItem(
      title: 'Just Game Engine 2.0 (dev.2 and dev.3)',
      when: 'Oct 2026',
      status: RoadmapStatus.shipped,
      icon: SiteIcon.layers,
      description:
          'Prefab files for every scene, 3D materials, 2D materials, '
          '2D lights and shadows, and screen materials (dev.2); animators '
          'and timelines that no longer write into the scene they play '
          '(dev.3).',
      tags: ['Engine'],
      url: Links.engineChangelog,
    ),
    RoadmapItem(
      title: 'just CLI 0.1',
      when: 'Oct 2026',
      status: RoadmapStatus.shipped,
      icon: SiteIcon.terminal,
      description:
          'just_core_cli and its game plugin, just_game_engine_cli: create, '
          'run and build games, manage scenes, check that releases hold no '
          'editor, and upgrade the engine\'s packages as one set.',
      tags: ['CLI', 'New'],
      url: '/cli',
    ),
    RoadmapItem(
      title: 'Level editor 0.1 (dev)',
      when: 'Oct 2026',
      status: RoadmapStatus.shipped,
      icon: SiteIcon.designServices,
      description:
          'just_game_engine_editor: a level editor that runs inside your '
          'game in debug builds. 2D and 3D scenes, Level Designer, '
          'materials, timelines, physics and play-testing on one undo stack.',
      tags: ['Editor', 'New'],
      url: '/editor',
    ),
    RoadmapItem(
      title: 'Just Game Engine 2.0 (dev)',
      when: 'Oct 15, 2026',
      status: RoadmapStatus.shipped,
      icon: SiteIcon.autoAwesome,
      description:
          'A breaking release: engines you create and dispose, opt-in 3D '
          'graphics and Jolt 3D physics, Box2D v3 2D physics, virtual '
          'cameras, timelines, level maps, action-based input and scene '
          'format 9 with migrations.',
      tags: ['Engine', 'Breaking'],
      url: '/docs/migration',
    ),
    RoadmapItem(
      title: 'Just Game Engine 1.6',
      when: 'May 30, 2026',
      status: RoadmapStatus.shipped,
      icon: SiteIcon.emojiEvents,
      description:
          'A developer terminal, game services (achievements, sign-in, '
          'leaderboards, currency, inventory, ads), subtitles and '
          'checkpoints; physics moved to just_physics_engine. 1.6.1 '
          '(Aug 2) added unified shape styling.',
      tags: ['Engine'],
    ),
    RoadmapItem(
      title: 'Just Game Engine 1.5',
      when: 'Apr 4, 2026',
      status: RoadmapStatus.shipped,
      icon: SiteIcon.movieFilter,
      description:
          'Post-processing shaders, sprite atlases, deterministic effects, '
          'localization and Yarn Spinner dialogue; audio on '
          'just_audio_engine. Later 1.5 releases added shape components and '
          'just_debugger.',
      tags: ['Engine'],
    ),
    RoadmapItem(
      title: 'Just Game Engine 1.4',
      when: 'Mar 21, 2026',
      status: RoadmapStatus.shipped,
      icon: SiteIcon.speed,
      description:
          'An architecture and performance overhaul, parallax backgrounds '
          'and a virtual joystick widget.',
      tags: ['Engine'],
    ),
    RoadmapItem(
      title: 'Just Game Engine 1.1 – 1.3',
      when: 'Mar 2026',
      status: RoadmapStatus.shipped,
      icon: SiteIcon.gridOn,
      description:
          'Rigid-body physics with impulse resolution (1.1), raycasting, '
          'ray tracing and audio components (1.2), and Tiled maps in the '
          'ECS (1.3).',
      tags: ['Engine'],
    ),
    RoadmapItem(
      title: 'Just Game Engine 1.0',
      when: 'Feb 16, 2026',
      status: RoadmapStatus.shipped,
      icon: SiteIcon.flag,
      description:
          'The first release: the game loop, rendering, sprites, animation, '
          'particles, physics, ECS, input, assets and audio.',
      tags: ['Engine'],
    ),
  ];
}
