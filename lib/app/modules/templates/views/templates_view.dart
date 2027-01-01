import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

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
import '../../../core/widgets/motion.dart';
import '../../../core/widgets/screenshot.dart';

@RoutePage()
class TemplatesView extends StatefulWidget {
  const TemplatesView({super.key});

  @override
  State<TemplatesView> createState() => _TemplatesViewState();
}

class _TemplatesViewState extends State<TemplatesView> {
  final _pageKey = GlobalKey<AppScaffoldState>();

  /// Each template's section, for the picker to glide to.
  final _sections = [for (final _ in SitePages.projectTemplates) GlobalKey()];

  @override
  void initState() {
    super.initState();
    Analytics.screen('templates');
  }

  void _show(int index) {
    Analytics.log('template_picked', {
      'template': SitePages.projectTemplates[index].id,
    });
    _pageKey.currentState?.reveal(_sections[index]);
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      key: _pageKey,
      children: [
        _Hero(onPick: _show),
        for (final (i, template) in SitePages.projectTemplates.indexed)
          _Template(key: _sections[i], template: template, first: i == 0),
        const _Shared(),
        const _Next(),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _Hero extends StatelessWidget {
  const _Hero({required this.onPick});

  /// Called with the index of the template picked.
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    const copy = SitePages.templates;
    final compact = context.isMobileOrSmaller;
    return GlowBackdrop(
      child: PageSection(
        top: compact ? 48 : 80,
        bottom: compact ? 32 : 48,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeading(
              eyebrow: copy.eyebrow,
              title: copy.heading,
              subtitle: copy.lede,
              large: true,
            ),
            const SizedBox(height: 22),
            Text(copy.note!, style: context.type.caption),
            SizedBox(height: compact ? 28 : 40),
            _Picker(onPick: onPick),
          ],
        ),
      ),
    );
  }
}

/// Every template as a small card, in rows of six, three or two; a card
/// glides the page to its template.
class _Picker extends StatelessWidget {
  const _Picker({required this.onPick});

  final ValueChanged<int> onPick;

  static const _minWidth = 150.0;
  static const _gap = 16.0;

  @override
  Widget build(BuildContext context) {
    final templates = SitePages.projectTemplates;
    return LayoutBuilder(
      builder: (context, constraints) {
        final fit = ((constraints.maxWidth + _gap) / (_minWidth + _gap))
            .floor();
        // Rows that come out even: six, three or two to a row.
        final columns = fit >= 6 ? 6 : (fit >= 3 ? 3 : 2);
        return Column(
          children: [
            for (var start = 0; start < templates.length; start += columns) ...[
              if (start > 0) const SizedBox(height: _gap),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var c = 0; c < columns; c++) ...[
                      if (c > 0) const SizedBox(width: _gap),
                      Expanded(
                        child: start + c < templates.length
                            ? _Pick(
                                template: templates[start + c],
                                onTap: () => onPick(start + c),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _Pick extends StatelessWidget {
  const _Pick({required this.template, required this.onTap});

  final SiteTemplate template;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.type;
    final poster = template.poster;
    return Semantics(
      label: '${template.name}: ${template.kind}',
      button: true,
      onTap: onTap,
      excludeSemantics: true,
      child: HoverCard(
        onTap: onTap,
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Image.asset(
                  poster.asset,
                  fit: BoxFit.cover,
                  cacheWidth: 480,
                  filterQuality: FilterQuality.medium,
                  frameBuilder: fadeInImage,
                  errorBuilder: (_, _, _) => ColoredBox(color: p.surfaceAlt),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(template.name, style: t.h4.copyWith(fontSize: 16)),
            ),
            const SizedBox(height: 2),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              // A line for each part of it ("2D racing", "Top-down"), so a
              // narrow card never breaks one in two.
              child: Text(
                [
                  for (final part in template.kind.split('·')) part.trim(),
                ].join('\n'),
                style: t.caption,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

/// One template: its pictures and what it is, then what it shows and how
/// to start from it.
class _Template extends StatelessWidget {
  const _Template({super.key, required this.template, required this.first});

  final SiteTemplate template;
  final bool first;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.type;
    final compact = context.isMobileOrSmaller;
    final s = template;

    final about = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Eyebrow(s.kind),
        const SizedBox(height: 12),
        Text(s.name, style: t.h2),
        const SizedBox(height: 12),
        Text(s.tagline, style: t.lead),
        const SizedBox(height: 14),
        Text(s.description, style: t.bodySmall),
        const SizedBox(height: 18),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [for (final tag in s.tags) Pill(label: tag, dot: false)],
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            AppButton(
              label: 'Get it on GitHub',
              url: s.repo,
              icon: Icons.code_rounded,
              compact: true,
            ),
          ],
        ),
      ],
    );

    // In two columns, the first taking the odd one.
    final half = (s.highlights.length + 1) ~/ 2;
    final shows = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('What it shows', style: t.h4),
        const SizedBox(height: 14),
        SplitRow(
          gap: 40,
          crossAxisAlignment: CrossAxisAlignment.start,
          start: CheckList(s.highlights.sublist(0, half)),
          end: CheckList(s.highlights.sublist(half)),
        ),
      ],
    );

    final start = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Start from it', style: t.h4),
        const SizedBox(height: 14),
        CodeBlock(code: s.getStarted, language: 'bash', title: 'terminal'),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(Icons.devices_rounded, size: 16, color: p.textMuted),
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(s.platforms, style: t.caption)),
          ],
        ),
      ],
    );

    return PageSection(
      // The gap between two templates is split above and below each, so
      // one the picker glides to stops a little below the nav bar.
      top: first ? (compact ? 8 : 16) : (compact ? 16 : 24),
      bottom: compact ? 32 : 48,
      child: Container(
        padding: EdgeInsets.all(compact ? 16 : 28),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: p.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SplitRow(
              startFlex: 7,
              endFlex: 5,
              gap: 40,
              crossAxisAlignment: CrossAxisAlignment.start,
              start: _Gallery(shots: s.shots),
              end: about,
            ),
            SizedBox(height: compact ? 28 : 36),
            Divider(height: 1, color: p.border),
            SizedBox(height: compact ? 28 : 36),
            shows,
            // Full width, so the clone command shows whole.
            SizedBox(height: compact ? 18 : 22),
            start,
          ],
        ),
      ),
    );
  }
}

/// A large picture with the template's others below it to pick from.
class _Gallery extends StatefulWidget {
  const _Gallery({required this.shots});

  final List<SiteImage> shots;

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final shots = widget.shots;
    final shot = shots[_index];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: ScreenshotFrame(
            key: ValueKey(shot.asset),
            shot: Shot(shot.asset, shot.alt),
            aspectRatio: shot.width / shot.height,
            glow: true,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            for (final (i, s) in shots.indexed) ...[
              if (i > 0) const SizedBox(width: 12),
              Expanded(
                child: _Thumb(
                  shot: s,
                  selected: i == _index,
                  onTap: () => setState(() => _index = i),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 12),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: Text(
            shot.alt,
            key: ValueKey(shot.asset),
            style: context.type.caption,
          ),
        ),
      ],
    );
  }
}

class _Thumb extends StatefulWidget {
  const _Thumb({
    required this.shot,
    required this.selected,
    required this.onTap,
  });

  final SiteImage shot;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_Thumb> createState() => _ThumbState();
}

class _ThumbState extends State<_Thumb> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final on = widget.selected;
    return Semantics(
      button: true,
      selected: on,
      label: widget.shot.alt,
      excludeSemantics: true,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                width: 1.5,
                color: on
                    ? p.accent
                    : (_hover ? p.borderStrong : Colors.transparent),
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(7),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 150),
                  opacity: on || _hover ? 1 : 0.6,
                  child: Image.asset(
                    widget.shot.asset,
                    fit: BoxFit.cover,
                    cacheWidth: 480,
                    filterQuality: FilterQuality.medium,
                    frameBuilder: fadeInImage,
                    errorBuilder: (_, _, _) => ColoredBox(color: p.surfaceAlt),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _Shared extends StatelessWidget {
  const _Shared();

  /// An icon for each of [SitePages.templateBasics], in its order.
  static const _icons = [
    Icons.design_services_outlined,
    Icons.data_object_rounded,
    Icons.verified_outlined,
    Icons.sports_esports_outlined,
    Icons.build_outlined,
    Icons.storefront_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    const heading = SitePages.templatesShared;
    assert(_icons.length == SitePages.templateBasics.length);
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
          CardGrid(
            children: [
              for (final (i, (title, body)) in SitePages.templateBasics.indexed)
                FeatureCard(icon: _icons[i], title: title, body: body),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _Next extends StatelessWidget {
  const _Next();

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    return PageSection(
      child: SplitRow(
        startFlex: 5,
        endFlex: 6,
        crossAxisAlignment: CrossAxisAlignment.start,
        start: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Eyebrow('Or start empty'),
            const SizedBox(height: 14),
            Text('A new game from the CLI.', style: t.h2),
            const SizedBox(height: 14),
            Text(
              'just create makes a game with its first level and the '
              'editor, on the Flutter the engine is made for. Add kits from '
              'the editor\'s Asset Store as the game needs them.',
              style: t.lead,
            ),
            const SizedBox(height: 24),
            const Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                AppButton(
                  label: 'The just CLI',
                  url: '/cli',
                  trailingIcon: Icons.arrow_forward_rounded,
                ),
                AppButton.secondary(
                  label: 'Quick start',
                  url: '/docs/quick-start',
                ),
              ],
            ),
          ],
        ),
        end: const CodeBlock(
          language: 'bash',
          title: 'terminal',
          code:
              'dart pub global activate just_core_cli\n'
              'just create my_game\n'
              'cd my_game\n'
              'just game run --editor',
        ),
      ),
    );
  }
}
