import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/site.dart';
import '../../../core/constants/site_pages.dart';
import '../../../core/services/analytics.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_type.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/cards.dart';
import '../../../core/widgets/code_block.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/screenshot.dart';

@RoutePage()
class EditorView extends StatefulWidget {
  const EditorView({super.key});

  @override
  State<EditorView> createState() => _EditorViewState();
}

class _EditorViewState extends State<EditorView> {
  @override
  void initState() {
    super.initState();
    Analytics.screen('editor');
  }

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(
      children: [
        _Hero(),
        _Gallery(),
        _Features(),
        _Setup(),
        _NeverShips(),
        _Shortcuts(),
        _PluginsAndKits(),
      ],
    );
  }
}

const _shots = [
  (
    '2D scene',
    Shot(
      'assets/screenshots/editor_2d_scene.webp',
      'A 2D level at night: a coin picked in the scene tree, moved with the '
          'gizmo, inside the game camera\'s frame.',
    ),
  ),
  (
    '3D scene',
    Shot(
      'assets/screenshots/editor_3d_scene.webp',
      'A 3D scene: gizmo, icons for lights, sounds and cameras, the game '
          'camera in a corner, scene tree, inspector and Assets dock.',
    ),
  ),
  (
    'Big levels',
    Shot(
      'assets/screenshots/editor_3d_city.webp',
      'A city of 10,000 entities: a street lamp and the reach of its light, '
          'and the menu of icons and gizmos. Its streets are © '
          'OpenStreetMap contributors.',
    ),
  ),
  (
    '2D lights',
    Shot(
      'assets/screenshots/editor_2d_lights.webp',
      'A 2D cave with normal-mapped rock and its lanterns\' light.',
    ),
  ),
  (
    'Level Designer',
    Shot(
      'assets/screenshots/editor_2d_level_designer.webp',
      'The Level Designer: a tile stamp over the Level Map, its layers, the '
          'tileset palette and the tool strip.',
    ),
  ),
  (
    '3D Level Designer',
    Shot(
      'assets/screenshots/editor_3d_level_designer.webp',
      'The 3D Level Designer: shapes and prefabs to place, view modes, '
          'groups and arrays.',
    ),
  ),
  (
    'Materials',
    Shot(
      'assets/screenshots/editor_3d_material.webp',
      'The 3D Material window: a material variant on a ball, lit by the '
          'scene\'s sky.',
    ),
  ),
  (
    'Particles',
    Shot(
      'assets/screenshots/editor_particles.webp',
      'The particle editor: an explosion made of six emitters.',
    ),
  ),
  (
    'Timeline',
    Shot(
      'assets/screenshots/editor_timeline.webp',
      'The Timeline dock\'s curves and a motion path drawn in the level.',
    ),
  ),
  (
    'Physics',
    Shot(
      'assets/screenshots/editor_physics.webp',
      'A collider edited with handles, the rigid body\'s card and the Physics '
          'Layers dock.',
    ),
  ),
  (
    'Profiler',
    Shot(
      'assets/screenshots/editor_profiler.webp',
      'The Profiler during a play-test: a frame\'s time, piece by piece.',
    ),
  ),
  (
    'Sprite Studio',
    Shot(
      'assets/screenshots/editor_sprite_studio.webp',
      'Sprite Studio: a pixel-art character with its frames and palette '
          '(just_sprite_editor, from the Asset Store).',
    ),
  ),
  (
    'Input actions',
    Shot(
      'assets/screenshots/editor_input_actions.webp',
      'Input actions on a drawn keyboard and mouse (just_input_editor, from '
          'the Asset Store).',
    ),
  ),
];

// ─────────────────────────────────────────────────────────────────────────────

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    final compact = context.isMobileOrSmaller;
    return GlowBackdrop(
      child: PageSection(
        top: compact ? 48 : 80,
        bottom: compact ? 40 : 64,
        child: SplitRow(
          startFlex: 5,
          endFlex: 6,
          gap: 48,
          start: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Pill(label: SitePages.editor.badge!),
              const SizedBox(height: 22),
              Text(SitePages.editor.heading, style: t.h1),
              const SizedBox(height: 18),
              Text(SitePages.editor.lede, style: t.lead),
              const SizedBox(height: 30),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: AppButton.forLinks(
                  SitePages.editor.actions,
                  primaryIcon: Icons.arrow_forward_rounded,
                ),
              ),
              const SizedBox(height: 24),
              Text(SitePages.editor.note!, style: t.caption),
            ],
          ),
          end: ScreenshotFrame(shot: _shots.first.$2, glow: true),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _Gallery extends StatefulWidget {
  const _Gallery();

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  int _index = 1;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.type;
    final (_, shot) = _shots[_index];
    return PageSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeading(
            eyebrow: 'Tour',
            title: 'Everything in one window.',
            subtitle:
                'Real levels, open in the editor. The extra toolbar buttons '
                'come from the Asset Store and from the modules each game '
                'installs.',
          ),
          const SizedBox(height: 32),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < _shots.length; i++)
                ChoiceChip(
                  label: Text(_shots[i].$1),
                  selected: i == _index,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _index = i),
                  labelStyle: t.label.copyWith(
                    fontSize: 13.5,
                    color: i == _index ? p.accentText : p.textSecondary,
                  ),
                  backgroundColor: p.surface,
                  selectedColor: p.accentSoft,
                  side: BorderSide(
                    color: i == _index
                        ? p.accent.withValues(alpha: 0.5)
                        : p.border,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: ScreenshotFrame(key: ValueKey(_index), shot: shot),
          ),
          const SizedBox(height: 14),
          Text(shot.caption, style: t.caption),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _Features extends StatelessWidget {
  const _Features();

  static const items = [
    (
      Icons.view_in_ar_outlined,
      '2D and 3D scenes',
      'Orbit-and-fly views, a 3D gizmo, picking by ray and placement on '
          'surfaces. Models are imported, cooked and pictured in the Assets '
          'dock, and your game\'s own renderer draws the scene.',
    ),
    (
      Icons.data_object_rounded,
      'Scenes are JSON',
      'Saved in assets/scenes/ with the play order in scenes.json. The game '
          'loads the same files; autosave keeps backups and offers to recover '
          'unsaved changes.',
    ),
    (
      Icons.play_circle_outline_rounded,
      'Play-testing in place',
      'Play, Pause, Step, Restart and speed, a game-camera preview, even '
          'frame pacing, and the level put back exactly as authored on Stop.',
    ),
    (
      Icons.grid_on_rounded,
      'Level Designer',
      'Tiles on square, isometric, staggered and hexagonal grids, a Tileset '
          'Editor, Tiled import and export, and a 3D designer.',
    ),
    (
      Icons.tune_rounded,
      'Inspector',
      'Built from each component\'s runtime definition: an editor for every '
          'field type, with colour, tag and entity pickers, and the input '
          'actions of the project\'s .input.json files. With several '
          'entities selected, one change is made on all of them.',
    ),
    (
      Icons.sports_basketball_outlined,
      'Physics',
      '2D and 3D bodies that look and work alike, collider handles in the '
          'viewport and named collision layers.',
    ),
    (
      Icons.videocam_outlined,
      'Cameras',
      'Virtual cameras previewed while you work, with their frames, zones '
          'and bounds drawn over the level.',
    ),
    (
      Icons.wb_twilight_rounded,
      'Lights and outdoors',
      'Lights, sky, weather, water and grass from the Add menu. Drag the '
          'hour along a day, pick the weather by its picture, and watch it '
          'move as you work.',
    ),
    (
      Icons.palette_outlined,
      'Materials',
      '2D and 3D materials edited in a window with a live preview, presets '
          'and variants.',
    ),
    (
      Icons.auto_awesome_outlined,
      'Particle effects',
      'Emitters, curves and gradients, trails and mesh particles, played '
          'live by the engine as you edit. Presets from muzzle flash to '
          'debris.',
    ),
    (
      Icons.format_paint_outlined,
      'Decals',
      'Bullet holes, scorch marks and road paint made with a live preview, '
          'then stamped onto a 3D level with K: a click for one, a drag for '
          'a row.',
    ),
    (
      Icons.smart_toy_outlined,
      'Work with your AI assistant',
      'Claude Code, Copilot or Codex can see the open level and change it, '
          'each change an undo step with its name. Off until you switch it '
          'on, and only from this computer.',
    ),
    (
      Icons.speed_rounded,
      'Profiler',
      'What a frame\'s time goes on, as a list or a flame graph, with memory, '
          'GPU costs and recordings to compare: of a play-test, or of a game '
          'running on a phone.',
    ),
    (
      Icons.map_outlined,
      'Maps, missions and saves',
      'Bake Map pictures the level from above for the minimap. Mission '
          'triggers, map markers and save ids are set in the inspector.',
    ),
    (
      Icons.inventory_2_outlined,
      'Import settings',
      'How a texture or a sound ships: its size and packing, or one channel '
          'and no silence. See or hear it as players will; your own file '
          'stays as it is.',
    ),
    (
      Icons.layers_outlined,
      'Levels of detail',
      'Set a model\'s levels of detail by preset or by hand. With '
          'just_lod_kit installed, Generate LODs builds each level and '
          'previews it.',
    ),
    (
      Icons.view_timeline_outlined,
      'Timeline',
      'Animate any component field with a dope sheet, curve editor, record '
          'mode and motion paths in the viewport.',
    ),
    (
      Icons.dashboard_outlined,
      'Docks',
      'Console, Assets, Timeline, Profiler, World, Problems, Tags, Physics '
          'Layers, History, Animator and Search.',
    ),
    (
      Icons.accessibility_new_rounded,
      'Accessibility',
      'Text size, high contrast, colour-blind safe colours, reduced motion, '
          'bigger targets and a visible focus ring.',
    ),
    (
      Icons.bolt_rounded,
      'Hot reload and modules',
      'Hot reload brings registries, modules and component definitions up to '
          'the code. Games, kits and plugins extend it with EditorModule.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return PageSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeading(
            eyebrow: 'Features',
            title: 'Made for building levels, not only placing sprites.',
          ),
          const SizedBox(height: 40),
          CardGrid(
            children: [
              for (final (icon, title, body) in items)
                FeatureCard(icon: icon, title: title, body: body),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _Setup extends StatelessWidget {
  const _Setup();

  static const _entryPoint =
      '''// lib/main_editor.dart: the editor's own entry point.
// ignore_for_file: depend_on_referenced_packages
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:just_game_engine/just_game_engine.dart';
import 'package:just_game_engine_editor/just_game_engine_editor.dart';

import 'main.dart' show MyGame;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // kDebugMode is a constant: release builds keep only the else branch.
  if (kDebugMode) {
    await _runEditor();
  } else {
    runApp(const MyGame());
  }
}

Future<void> _runEditor() async {
  final engine = Engine();
  await engine.initialize();
  final plugin = await JustGameEditorPlugin.register(
    engine: engine,
    modules: [MyGameModule()],
  );
  engine.start();
  runApp(MaterialApp(
    home: JustGameEngineEditor(engine: engine, plugin: plugin),
  ));
}''';

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    final p = context.palette;

    Widget step(int n, String title, String body, Widget content) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: p.accentSoft,
              shape: BoxShape.circle,
              border: Border.all(color: p.accent.withValues(alpha: 0.4)),
            ),
            child: Text(
              '$n',
              style: t.label.copyWith(color: p.accentText, fontSize: 14),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(title, style: t.h4),
                const SizedBox(height: 6),
                Text(body, style: t.bodySmall),
                const SizedBox(height: 14),
                content,
              ],
            ),
          ),
        ],
      );
    }

    return PageSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeading(
            eyebrow: 'Set up',
            title: 'Three steps to your first level.',
            subtitle:
                'A game made with just create has all of this already. To add '
                'the editor to a game you already have:',
          ),
          const SizedBox(height: 40),
          step(
            1,
            'Add it as a dev dependency',
            'Only the editor entry point imports it, so it never ships. Each '
                'editor release is made for one engine release: '
                '${Versions.editor} is for just_game_engine ${Versions.engine}, '
                'on Flutter ${Versions.flutterSeries} (${Versions.flutter} or '
                'newer).',
            const CommandLine('flutter pub add --dev just_game_engine_editor'),
          ),
          const SizedBox(height: 32),
          step(
            2,
            'Give the editor an entry point of its own',
            'Keep lib/main.dart free of the editor. Branching on kDebugMode '
                'lets the compiler drop the editor from profile and release '
                'builds.',
            const CodeBlock(code: _entryPoint, title: 'lib/main_editor.dart'),
          ),
          const SizedBox(height: 32),
          step(
            3,
            'Run it from the project folder',
            'The editor reads and saves the project\'s files, so start it from '
                'the project root. Press F1 to show or hide it. In a project '
                'made with just, the editor says when it runs on another '
                'Flutter than the one the project pins: run just sdk install, '
                'then just game run --editor.',
            const CommandLine('flutter run -t lib/main_editor.dart -d windows'),
          ),
          const SizedBox(height: 36),
          const Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              AppButton(
                label: 'Full setup guide',
                url: '/docs/editor',
                trailingIcon: Icons.arrow_forward_rounded,
              ),
              AppButton.secondary(
                label: 'Start with the CLI',
                url: '/cli',
                trailingIcon: Icons.arrow_forward_rounded,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _NeverShips extends StatelessWidget {
  const _NeverShips();

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    return PageSection(
      child: SplitRow(
        crossAxisAlignment: CrossAxisAlignment.start,
        start: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Eyebrow('Release safety'),
            const SizedBox(height: 14),
            Text('Never part of a release build.', style: t.h2),
            const SizedBox(height: 14),
            Text(
              'A profile or release build of your game holds no editor code, '
              'and the CLI can prove it.',
              style: t.lead,
            ),
          ],
        ),
        end: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CheckList([
              'The game\'s entry point, lib/main.dart, never imports the '
                  'editor.',
              'The editor entry point branches on kDebugMode, so the compiler '
                  'drops the editor outside debug builds. just doctor checks '
                  'that main keeps this shape.',
              'Editor packages are dev dependencies, so Windows and Linux '
                  'release builds leave out the native plugins only they '
                  'bring.',
              'just game check walks the game\'s imports, and fails if one '
                  'reaches the editor or if it could not look everywhere.',
              'just game build <platform> builds, then checks the build holds '
                  'no editor.',
            ]),
            SizedBox(height: 12),
            CommandLine('just game build windows'),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _Shortcuts extends StatelessWidget {
  const _Shortcuts();

  static const keys = [
    (['F1'], 'Show or hide the editor'),
    (['F2'], 'Open or shut the dock panel'),
    (['F3'], 'Open or close the Level Designer'),
    (['F4'], 'The game camera preview'),
    (['F5'], 'Play or stop'),
    (['Shift', 'F5'], 'Restart the play-test'),
    (['F6'], 'Pause or resume'),
    (['F10'], 'Step one frame'),
    (['Q', 'W', 'E', 'R'], 'All, Move, Scale, Rotate'),
    (['Ctrl', 'S'], 'Save the scene'),
    (['Ctrl', 'Z'], 'Undo'),
    (['Ctrl', 'Y'], 'Redo'),
    (['Ctrl', ','], 'Settings'),
    (['Ctrl', 'Shift', 'G'], 'Open the Asset Store'),
  ];

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    return PageSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeading(
            eyebrow: 'Shortcuts',
            title: 'The keys to learn first.',
            subtitle:
                'Every command\'s keys can be changed in Settings → Keyboard. '
                'On macOS, Cmd stands in for Ctrl.',
          ),
          const SizedBox(height: 32),
          CardGrid(
            maxColumns: 2,
            minItemWidth: 320,
            spacing: 10,
            children: [
              for (final (combo, action) in keys)
                HoverCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Expanded(child: Text(action, style: t.bodySmall)),
                      const SizedBox(width: 12),
                      for (final (i, key) in combo.indexed) ...[
                        if (i > 0) const SizedBox(width: 6),
                        _KeyCap(key),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _KeyCap extends StatelessWidget {
  const _KeyCap(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      constraints: const BoxConstraints(minWidth: 30),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      alignment: Alignment.center,
      // A rounded border must be one colour (Flutter throws while painting
      // otherwise, and the label never draws), so the keycap's darker bottom
      // ledge is a hard shadow rather than a bottom BorderSide.
      decoration: BoxDecoration(
        color: p.surfaceAlt,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: p.border),
        boxShadow: [
          BoxShadow(color: p.borderStrong, offset: const Offset(0, 2)),
        ],
      ),
      child: Text(
        label,
        style: context.type.code.copyWith(
          fontSize: 12.5,
          color: p.textPrimary,
          height: 1.3,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _PluginsAndKits extends StatelessWidget {
  const _PluginsAndKits();

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    final p = context.palette;

    Widget kind(
      IconData icon,
      String title,
      String body,
      String where,
      List<String> examples,
    ) {
      return HoverCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconBadge(icon),
            const SizedBox(height: 18),
            Text(title, style: t.h3),
            const SizedBox(height: 8),
            Text(body, style: t.bodySmall),
            const SizedBox(height: 16),
            Text(
              where,
              style: t.code.copyWith(fontSize: 13, color: p.accentText),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final e in examples)
                  Pill(label: e, dot: false, color: p.textSecondary),
              ],
            ),
          ],
        ),
      );
    }

    return PageSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeading(
            eyebrow: 'Extend it',
            title: 'Plugins and kits from the Asset Store.',
            subtitle:
                'The Asset Store is part of the editor. Open it with the shop '
                'button under the transform tools, Ctrl+Shift+G, or Get assets '
                'from the store in the Assets dock, to browse, install, update '
                'and remove plugins, kits, art and sound. It offers only the '
                'versions made for your project\'s engine and editor, and the '
                'same store runs from a terminal.',
          ),
          const SizedBox(height: 36),
          CardGrid(
            maxColumns: 2,
            minItemWidth: 320,
            children: [
              kind(
                Icons.extension_outlined,
                'Plugin',
                'Tools for the editor only: a window, a dock, an asset '
                    'editor. Nothing of it ships.',
                'dev_dependencies',
                [
                  'just_sprite_editor',
                  'just_input_editor',
                  'just_animator_editor',
                  'just_rig_editor',
                  'just_ui_editor',
                ],
              ),
              kind(
                Icons.inventory_2_outlined,
                'Kit',
                'Game code and its editor half: components and systems the '
                    'game runs, plus the prefabs, tools and fields to place '
                    'them.',
                'dependencies',
                [
                  'just_platformer_kit',
                  'just_third_person_kit',
                  'just_world_builder_kit',
                  'just_first_person_kit',
                  'just_racing_kit',
                  'just_navigation_kit',
                  'just_traffic_kit',
                  'just_crowd_kit',
                  'just_lod_kit',
                  'just_streaming_kit',
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          const CodeBlock(
            language: 'bash',
            title: 'terminal',
            code:
                'just add just_sprite_editor      # just store install\n'
                'just remove just_sprite_editor   # just store uninstall\n'
                'just store list',
          ),
          const SizedBox(height: 18),
          Text(
            'The store puts plugins and kits in plugins/{category}/{name}/ and '
            'art and sound in packages/{category}/{name}/, adds them to '
            'pubspec.yaml, and rewrites the generated lists of editor modules '
            'and engine extensions. Each change is previewed first, and files '
            'you changed by hand are kept aside. Hot restart (R) the editor '
            'after installing code. When an upgrade leaves an installed '
            'plugin behind, the Problems dock says so.',
            style: t.bodySmall,
          ),
          const SizedBox(height: 28),
          _PlatformNote(),
        ],
      ),
    );
  }
}

class _PlatformNote extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.type;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: p.info.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(color: p.info, width: 3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: p.info, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Editing runs in debug builds on a desktop, started from the '
              'project folder: verified on Windows, while macOS and Linux are '
              'untested so far. On a phone, a tablet or the web the game runs '
              'without the editor. On macOS, set '
              'com.apple.security.app-sandbox to false in '
              'DebugProfile.entitlements so the editor can write the project; '
              'the Asset Store also needs com.apple.security.network.client '
              'there, which just create adds.',
              style: t.bodySmall.copyWith(
                color: p.textPrimary.withValues(alpha: 0.85),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
