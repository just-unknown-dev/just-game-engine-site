import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/features_data.dart';
import '../../../core/constants/site.dart';
import '../../../core/constants/site_pages.dart';
import '../../../core/services/analytics.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_type.dart';
import '../../../core/utils/open_link.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_nav_bar.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/cards.dart';
import '../../../core/widgets/code_block.dart';
import '../../../core/widgets/game_showcase.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/logo.dart';
import '../../../core/widgets/screenshot.dart';
import '../../../core/widgets/site_icons.dart';
import '../../../core/widgets/video_embed.dart';
import 'widgets/animated_background.dart';

@RoutePage()
class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final _pageKey = GlobalKey<AppScaffoldState>();
  final _whatsNewKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    Analytics.screen('home');
  }

  void _showWhatsNew() => _pageKey.currentState?.reveal(_whatsNewKey);

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      key: _pageKey,
      children: [
        _Hero(onWhatsNew: _showWhatsNew),
        const _Stats(),
        const _Trailer(),
        const _Games(),
        const _Showcase(),
        const _Toolkit(),
        _WhatsNew(key: _whatsNewKey),
        const _Subsystems(),
        const _GetStarted(),
        const _Resources(),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Hero
// ─────────────────────────────────────────────────────────────────────────────

class _Hero extends StatelessWidget {
  const _Hero({required this.onWhatsNew});

  final VoidCallback onWhatsNew;

  @override
  Widget build(BuildContext context) {
    final compact = context.isMobileOrSmaller;
    final p = context.palette;
    final t = context.type;
    final viewport = MediaQuery.sizeOf(context).height - AppNavBar.height;
    final height = compact ? null : viewport.clamp(620.0, 780.0);

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Pill(
          label: SitePages.home.badge!,
          trailing: Icons.arrow_downward_rounded,
          onTap: onWhatsNew,
        ),
        const SizedBox(height: 26),
        Text(
          SitePages.home.eyebrow!,
          style: GoogleFonts.majorMonoDisplay(
            fontSize: compact ? 18 : 22,
            color: p.accentText,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 14),
        Text(SitePages.home.heading, style: t.display),
        const SizedBox(height: 22),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Text(SitePages.home.lede, style: t.lead),
        ),
        const SizedBox(height: 34),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: AppButton.forLinks(SitePages.home.actions),
        ),
        const SizedBox(height: 28),
        Text(SitePages.home.note!, style: t.caption),
      ],
    );

    return SizedBox(
      height: height,
      child: AnimatedStudioBackground(
        child: PageSection(
          top: compact ? 48 : 0,
          bottom: compact ? 64 : 24,
          child: compact
              ? text
              : Row(
                  children: [
                    Expanded(flex: 3, child: text),
                    const SizedBox(width: 48),
                    const Expanded(
                      flex: 2,
                      child: Center(child: LogoCard(size: 250)),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// By the numbers
// ─────────────────────────────────────────────────────────────────────────────

class _Stats extends StatelessWidget {
  const _Stats();

  @override
  Widget build(BuildContext context) {
    return const PageSection(
      top: 8,
      bottom: 24,
      child: CardGrid(
        maxColumns: 4,
        minItemWidth: 200,
        spacing: 16,
        children: [
          StatTile(value: '2,500+', label: 'Passing engine tests'),
          StatTile(value: '6', label: 'Platforms via Flutter'),
          StatTile(value: '2D + 3D', label: '3D graphics and physics opt-in'),
          StatTile(value: 'BSD-3', label: 'Open-source license'),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Trailer
// ─────────────────────────────────────────────────────────────────────────────

class _Trailer extends StatelessWidget {
  const _Trailer();

  @override
  Widget build(BuildContext context) {
    const heading = SitePages.homeTrailer;
    return PageSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeading(
            eyebrow: heading.eyebrow,
            title: heading.title,
            subtitle: heading.subtitle,
          ),
          const SizedBox(height: 40),
          const VideoEmbed(video: SitePages.trailer),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Games made with the engine
// ─────────────────────────────────────────────────────────────────────────────

class _Games extends StatelessWidget {
  const _Games();

  @override
  Widget build(BuildContext context) {
    const heading = SitePages.homeGames;
    return PageSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeading(
            eyebrow: heading.eyebrow,
            title: heading.title,
            subtitle: heading.subtitle,
          ),
          const SizedBox(height: 40),
          const GameShowcase(games: SitePages.games),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Showcase
// ─────────────────────────────────────────────────────────────────────────────

class _Showcase extends StatelessWidget {
  const _Showcase();

  /// The engine README's pictures, in its order: two rows of 2D and 3D,
  /// then the material garden.
  static const shots = [
    Shot(
      'assets/screenshots/jge_2d_platformer_day.webp',
      'A 2D bamboo forest level: tile map, parallax backdrops, a ninja '
          'sprite and a patrolling oni.',
    ),
    Shot(
      'assets/screenshots/jge_3d_third_person.webp',
      'A 3D third-person hero in a training arena: PBR materials, shadows, '
          'point lights, sky and fog.',
    ),
    Shot(
      'assets/screenshots/jge_2d_platformer_night.webp',
      'A 2D moonlit castle with 2D lights, materials and particles.',
    ),
    Shot(
      'assets/screenshots/jge_3d_arena.webp',
      'The 3D training arena from above.',
    ),
  ];

  static const garden = Shot(
    'assets/screenshots/jge_3d_materials.webp',
    '3D shapes with PBR materials: gold, chrome, glass, emissive, copper, '
        'jade, ruby and a faceted gem.',
  );

  @override
  Widget build(BuildContext context) {
    return PageSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeading(
            eyebrow: 'Showcase',
            title: 'Levels made in the editor, run by the engine.',
            subtitle:
                'The showcase scenes from the project templates: saved by the '
                'editor as JSON, then loaded and played by the engine. The '
                'night level adds its particles in code.',
          ),
          const SizedBox(height: 40),
          CardGrid(
            maxColumns: 2,
            minItemWidth: 340,
            spacing: 24,
            children: [
              for (final shot in shots)
                ScreenshotFrame(shot: shot, showCaption: true),
            ],
          ),
          const SizedBox(height: 24),
          const ScreenshotFrame(shot: garden, showCaption: true),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// The toolkit
// ─────────────────────────────────────────────────────────────────────────────

class _Toolkit extends StatelessWidget {
  const _Toolkit();

  @override
  Widget build(BuildContext context) {
    return const PageSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeading(
            eyebrow: 'The toolkit',
            title: 'Engine, editor and CLI, made to work together.',
            subtitle:
                'Write the game in Dart, lay out its levels in the editor, '
                'and let the CLI create, run, check and upgrade the project.',
          ),
          SizedBox(height: 40),
          CardGrid(
            children: [
              _ToolCard(
                icon: Icons.memory_rounded,
                name: 'Engine',
                package: 'just_game_engine',
                version: Versions.engine,
                body:
                    'An ECS world, JSON scenes, physics, cameras, timelines, '
                    'audio and input, drawn inside an ordinary Flutter '
                    'widget.',
                url: '/features',
                linkLabel: 'Explore the engine',
              ),
              _ToolCard(
                icon: Icons.design_services_outlined,
                name: 'Editor',
                package: 'just_game_engine_editor',
                version: Versions.editor,
                body:
                    'A level editor that runs inside your game in debug '
                    'builds, and is never part of a release.',
                url: '/editor',
                linkLabel: 'Tour the editor',
              ),
              _ToolCard(
                icon: Icons.terminal_rounded,
                name: 'CLI',
                package: 'just_game_engine_cli',
                version: Versions.gameCli,
                body:
                    'Create, run and build games with just, keep the '
                    'engine\'s packages in step, and migrate old files.',
                url: '/cli',
                linkLabel: 'See the commands',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ToolCard extends StatelessWidget {
  const _ToolCard({
    required this.icon,
    required this.name,
    required this.package,
    required this.version,
    required this.body,
    required this.url,
    required this.linkLabel,
  });

  final IconData icon;
  final String name;
  final String package;
  final String version;
  final String body;
  final String url;
  final String linkLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    final p = context.palette;
    return HoverCard(
      url: url,
      padding: const EdgeInsets.all(26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconBadge(icon),
              const Spacer(),
              Pill(label: version, dot: false),
            ],
          ),
          const SizedBox(height: 22),
          Text(name, style: t.h3),
          const SizedBox(height: 4),
          Text(
            package,
            style: t.code.copyWith(fontSize: 13, color: p.textMuted),
          ),
          const SizedBox(height: 12),
          Text(body, style: t.bodySmall),
          const Spacer(),
          const SizedBox(height: 20),
          Row(
            children: [
              Text(
                linkLabel,
                style: t.label.copyWith(fontSize: 14, color: p.accentText),
              ),
              const SizedBox(width: 6),
              Icon(Icons.arrow_forward_rounded, size: 15, color: p.accentText),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// What's new in 2.1
// ─────────────────────────────────────────────────────────────────────────────

class _WhatsNew extends StatelessWidget {
  const _WhatsNew({super.key});

  static const items = [
    (
      Icons.account_tree_outlined,
      'Animator layers and actions',
      'Upper layers through bone masks, sub-state machines, conduits, state '
          'events and behaviours, and actions (montages) on slot layers.',
      '/docs/sprites',
    ),
    (
      Icons.accessibility_new_rounded,
      '3D skeletons',
      'Clips retargeted or mirrored from other models, root motion, IK, '
          'spring bones, face shapes and ragdolls.',
      '/docs/skeletons-3d',
    ),
    (
      Icons.emoji_people_rounded,
      '2D skeletons',
      'Characters made of parts on bones, drawn in one pass: bending meshes, '
          'skins, hitboxes, IK and ragdolls.',
      '/docs/skeletons-2d',
    ),
    (
      Icons.public_rounded,
      'Big 3D worlds',
      'Levels of detail, HLOD, occlusion culling and static batching, and '
          'levels streamed around the player with a floating origin.',
      Links.engineChangelog,
    ),
    (
      Icons.auto_awesome_outlined,
      '3D particle effects',
      'Bursts, shapes, forces and sub-emitters, with trails, lit mesh '
          'particles, world collision and soft particles.',
      '/docs/particles',
    ),
    (
      Icons.format_paint_outlined,
      'Decals',
      'Bullet holes, scorch marks and paint, laid by game code or kept in a '
          'scene, lit and shadowed as the surface is.',
      '/docs/graphics-3d',
    ),
    (
      Icons.directions_car_outlined,
      'Wheeled vehicles',
      'Cars, trucks and karts on Jolt: suspension, steering, brakes, an '
          'engine and a gearbox that shifts by itself.',
      '/docs/physics-3d',
    ),
    (
      Icons.back_hand_outlined,
      'First-person hands',
      'A viewmodel layer draws hands and weapons over the world through a '
          'lens of their own, so they never sink into a wall.',
      Links.engineChangelog,
    ),
    (
      Icons.speed_rounded,
      'Even frame pacing',
      'Turned on, a game whose frames miss a fast display\'s beat draws '
          'evenly on every few refreshes: a steady 90 a second at 180 Hz.',
      Links.engineChangelog,
    ),
    (
      Icons.design_services_outlined,
      'Made in the editor',
      'Editor 0.2 adds particle effect and decal windows with live '
          'previews, and stamps decals onto a 3D level.',
      '/editor',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.type;
    return PageSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeading(
            eyebrow: 'New in 2.1',
            title: 'Characters that come alive, worlds that go on.',
            subtitle:
                '2.1.0 builds on 2.0, and 2.0 scenes load as they are. The '
                'animator grows layers and actions, skeletons come to 2D and '
                '3D, and 3D worlds get the tools to go big. The highlights:',
          ),
          const SizedBox(height: 36),
          Container(
            padding: EdgeInsets.all(context.isMobileOrSmaller ? 20 : 32),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: p.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CardGrid(
                  maxColumns: 2,
                  minItemWidth: 340,
                  spacing: 8,
                  children: [
                    for (final (icon, title, body, url) in items)
                      _NewItem(icon: icon, title: title, body: body, url: url),
                  ],
                ),
                const SizedBox(height: 24),
                Divider(color: p.border),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const AppButton(
                      label: 'Migrating from 1.x',
                      url: '/docs/migration',
                      trailingIcon: Icons.arrow_forward_rounded,
                    ),
                    const AppButton.secondary(
                      label: 'Full changelog',
                      url: Links.engineChangelog,
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: Text(
                        'Still on 1.x? ${Versions.engineLegacy} is the last '
                        '1.x release.',
                        style: t.caption,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NewItem extends StatelessWidget {
  const _NewItem({
    required this.icon,
    required this.title,
    required this.body,
    required this.url,
  });

  final IconData icon;
  final String title;
  final String body;
  final String url;

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    return HoverCard(
      url: url,
      color: Colors.transparent,
      bordered: false,
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBadge(icon, size: 38),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: t.h4),
                const SizedBox(height: 4),
                Text(body, style: t.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Subsystems
// ─────────────────────────────────────────────────────────────────────────────

class _Subsystems extends StatelessWidget {
  const _Subsystems();

  @override
  Widget build(BuildContext context) {
    return PageSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeading(
            eyebrow: SitePages.homeSubsystems.eyebrow,
            title: SitePages.homeSubsystems.title,
            subtitle: SitePages.homeSubsystems.subtitle,
          ),
          const SizedBox(height: 40),
          CardGrid(
            children: [
              for (final area in FeaturesData.home)
                FeatureCard(
                  icon: area.icon.data,
                  title: area.name,
                  body: area.summary,
                  url: area.docsPath,
                  linkLabel: 'Read the docs',
                ),
            ],
          ),
          const SizedBox(height: 32),
          const AppButton.secondary(
            label: 'See every feature',
            url: '/features',
            trailingIcon: Icons.arrow_forward_rounded,
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Get started
// ─────────────────────────────────────────────────────────────────────────────

class _GetStarted extends StatelessWidget {
  const _GetStarted();

  static const _quickStart = '''import 'package:flutter/material.dart';
import 'package:just_game_engine/just_game_engine.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final engine = Engine(
    config: const EngineConfig(defaultSystems: DefaultSystems.all),
  );
  await engine.initialize();

  // A floor, and a ball that falls onto it.
  engine.world
    ..createEntityWithComponents([
      TransformComponent(position: Vector3(0, 200, 0)),
      Rectangle2DComponent(width: 600, height: 24),
      Collider2DComponent(shape: Collider2DShape.matchShape),
    ], name: 'Floor')
    ..createEntityWithComponents([
      TransformComponent(position: Vector3(0, -150, 0)),
      Circle2DComponent(radius: 24),
      RigidBody2DComponent(),
      Collider2DComponent(shape: Collider2DShape.matchShape),
    ], name: 'Ball');

  engine.start();
  runApp(MaterialApp(home: GameWidget(engine: engine)));
}''';

  @override
  Widget build(BuildContext context) {
    final t = context.type;

    Widget step(String title, String body, Widget command) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: t.h4),
        const SizedBox(height: 6),
        Text(body, style: t.bodySmall),
        const SizedBox(height: 14),
        command,
      ],
    );

    return PageSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeading(
            eyebrow: 'Get started',
            title: 'From zero to a running game.',
            subtitle:
                'Start a new game with the CLI, or add the engine to a '
                'Flutter app you already have.',
          ),
          const SizedBox(height: 40),
          SplitRow(
            crossAxisAlignment: CrossAxisAlignment.start,
            gap: 40,
            startFlex: 5,
            endFlex: 6,
            start: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                step(
                  'A new game, with the CLI',
                  'Installs the just tool, creates a game from the template '
                      'on the Flutter the engine is made for, and runs it '
                      'with the editor.',
                  const CodeBlock(
                    language: 'bash',
                    title: 'terminal',
                    code:
                        'dart pub global activate just_core_cli\n'
                        'just create my_game\n'
                        'cd my_game\n'
                        'just game run --editor',
                  ),
                ),
                const SizedBox(height: 32),
                step(
                  'In an existing Flutter app',
                  'Add the engine, and hold Flutter to ${Versions.flutterSeries} '
                      'in your pubspec: each engine release is made for one '
                      'Flutter minor series.',
                  const CommandLine(
                    'flutter pub add "just_game_engine:${Versions.engineConstraint}"',
                  ),
                ),
                const SizedBox(height: 32),
                const Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    AppButton(
                      label: 'Read the quick start',
                      url: '/docs/quick-start',
                      trailingIcon: Icons.arrow_forward_rounded,
                    ),
                    AppButton.secondary(
                      label: 'Installation guide',
                      url: '/docs/installation',
                    ),
                  ],
                ),
              ],
            ),
            end: const CodeBlock(code: _quickStart, title: 'lib/main.dart'),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Resources
// ─────────────────────────────────────────────────────────────────────────────

class _Resources extends StatelessWidget {
  const _Resources();

  static const items = [
    (
      Icons.menu_book_outlined,
      'Documentation',
      'Guides for every subsystem, written for ${Versions.engine}, and '
          'served to AI tools as llms.txt.',
      '/docs/introduction',
    ),
    (
      Icons.data_object_rounded,
      'API reference',
      'Every public class and member, on pub.dev.',
      Links.apiReference,
    ),
    (
      Icons.code_rounded,
      'Source code',
      'The engine, editor and CLI repositories on GitHub.',
      Links.org,
    ),
    (
      Icons.play_circle_outline_rounded,
      'Live examples',
      'Runnable demos in the browser, feature by feature, for 2.0.',
      Links.examples,
    ),
    (
      Icons.forum_outlined,
      'Discord',
      'Ask questions and share what you build.',
      Links.discord,
    ),
    (
      Icons.inventory_2_outlined,
      'pub.dev',
      'The engine and the rest of the just_* packages.',
      Links.publisher,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    final p = context.palette;
    return PageSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeading(
            eyebrow: 'Resources',
            title: 'Docs, API reference and source.',
          ),
          const SizedBox(height: 36),
          CardGrid(
            minItemWidth: 300,
            spacing: 16,
            children: [
              for (final (icon, title, body, url) in items)
                HoverCard(
                  url: url,
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      IconBadge(icon, size: 40),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(child: Text(title, style: t.h4)),
                                const SizedBox(width: 6),
                                Icon(
                                  isExternal(url)
                                      ? Icons.north_east_rounded
                                      : Icons.arrow_forward_rounded,
                                  size: 14,
                                  color: p.textMuted,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(body, style: t.bodySmall),
                          ],
                        ),
                      ),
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
