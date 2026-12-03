import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../constants/site_pages.dart';
import '../services/analytics.dart';
import '../theme/app_palette.dart';
import '../theme/app_type.dart';
import '../utils/open_link.dart';
import '../utils/responsive.dart';
import 'app_button.dart';
import 'cards.dart';
import 'layout.dart';
import 'motion.dart';
import 'game_frame_stub.dart'
    if (dart.library.js_interop) 'game_frame_web.dart'
    as impl;

/// Games made with the engine, in one container: a tab for each, then a
/// stage that shows the picked game's poster until it is played, and then
/// the game itself, under its description, controls and links.
///
/// A game costs nothing until it is played, and only one runs at a time:
/// picking another tab unloads it. On a phone, and off the web, playing
/// opens the game in its own tab, where it has the whole screen and its
/// touch controls.
class GameShowcase extends StatefulWidget {
  const GameShowcase({super.key, required this.games});

  final List<SiteGame> games;

  @override
  State<GameShowcase> createState() => _GameShowcaseState();
}

class _GameShowcaseState extends State<GameShowcase> {
  int _index = 0;
  bool _playing = false;
  bool _hover = false;

  /// The game's `<iframe>`, once Flutter has made it.
  Object? _frame;

  SiteGame get _game => widget.games[_index];

  /// Whether the game plays on this page rather than in its own tab.
  bool get _inPlace => kIsWeb && !context.isMobileOrSmaller;

  void _pick(int index) {
    if (index == _index) return;
    setState(() {
      _index = index;
      _stopped();
    });
  }

  void _play() {
    final game = _game;
    Analytics.log('game_play', {
      'game': game.id,
      'where': _inPlace ? 'page' : 'tab',
    });
    if (!_inPlace) {
      openLink(context, game.url);
      return;
    }
    setState(() {
      _playing = true;
      _hover = false;
    });
  }

  void _stop() => setState(_stopped);

  void _stopped() {
    _playing = false;
    _hover = false;
    _frame = null;
  }

  void _fullScreen() {
    final frame = _frame;
    if (frame == null) return;
    Analytics.log('game_full_screen', {'game': _game.id});
    impl.showFullScreen(frame);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final compact = context.isMobileOrSmaller;
    final game = _game;

    return Container(
      padding: EdgeInsets.all(compact ? 16 : 24),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            container: true,
            label: 'Games',
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (i, g) in widget.games.indexed)
                  _GameTab(
                    game: g,
                    selected: i == _index,
                    onTap: () => _pick(i),
                  ),
              ],
            ),
          ),
          SizedBox(height: compact ? 16 : 20),
          _stage(context, game),
          SizedBox(height: compact ? 20 : 28),
          SplitRow(
            crossAxisAlignment: CrossAxisAlignment.start,
            gap: 40,
            startFlex: 3,
            endFlex: 2,
            start: _About(game: game),
            end: _controls(context, game),
          ),
        ],
      ),
    );
  }

  Widget _stage(BuildContext context, SiteGame game) {
    final p = context.palette;
    final lit = _hover || _playing;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: lit ? p.accent.withValues(alpha: 0.6) : p.border,
        ),
        boxShadow: [
          BoxShadow(
            color: p.accent.withValues(alpha: p.isDark ? 0.14 : 0.10),
            blurRadius: 60,
            spreadRadius: 1,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(13),
        child: AspectRatio(
          aspectRatio: game.poster.width / game.poster.height,
          child: _playing
              ? HtmlElementView.fromTagName(
                  // A new frame for each game played.
                  key: ValueKey(game.id),
                  tagName: 'iframe',
                  onElementCreated: (element) {
                    _frame = element;
                    impl.configureGameFrame(
                      element,
                      src: game.url,
                      title: '${game.name}, a game made with Just Game Engine',
                    );
                  },
                )
              : _Poster(
                  key: ValueKey(game.id),
                  game: game,
                  hover: _hover,
                  opensTab: !_inPlace,
                  onHover: (h) => setState(() => _hover = h),
                  onPlay: _play,
                ),
        ),
      ),
    );
  }

  Widget _controls(BuildContext context, SiteGame game) {
    final p = context.palette;
    final t = context.type;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.keyboard_outlined, size: 18, color: p.textMuted),
            const SizedBox(width: 8),
            Text('Controls', style: t.h4.copyWith(fontSize: 16)),
          ],
        ),
        const SizedBox(height: 8),
        Text(game.controls, style: t.bodySmall),
        const SizedBox(height: 6),
        Text(
          'Gamepads and touch screens work too. Sound starts at the first '
          'key or click.',
          style: t.caption,
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            if (_playing) ...[
              AppButton(
                label: 'Full screen',
                icon: Icons.fullscreen_rounded,
                compact: true,
                onPressed: _fullScreen,
              ),
              AppButton.secondary(
                label: 'Stop',
                icon: Icons.stop_rounded,
                compact: true,
                onPressed: _stop,
              ),
            ] else
              AppButton(
                label: 'Play ${game.name}',
                icon: Icons.play_arrow_rounded,
                compact: true,
                onPressed: _play,
              ),
            AppButton.secondary(
              label: 'Open in a new tab',
              url: game.url,
              compact: true,
            ),
          ],
        ),
      ],
    );
  }
}

/// A game's tab: its icon and name, lit when it is the one on the stage.
class _GameTab extends StatefulWidget {
  const _GameTab({
    required this.game,
    required this.selected,
    required this.onTap,
  });

  final SiteGame game;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_GameTab> createState() => _GameTabState();
}

class _GameTabState extends State<_GameTab> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.type;
    final on = widget.selected;
    return Semantics(
      button: true,
      selected: on,
      label: widget.game.name,
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: widget.onTap,
          onHover: (h) => setState(() => _hover = h),
          borderRadius: BorderRadius.circular(12),
          mouseCursor: SystemMouseCursors.click,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.fromLTRB(6, 6, 16, 6),
            decoration: BoxDecoration(
              color: on || _hover ? p.surfaceAlt : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: on
                    ? p.accent.withValues(alpha: 0.7)
                    : (_hover ? p.borderStrong : p.border),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    widget.game.icon,
                    width: 34,
                    height: 34,
                    filterQuality: FilterQuality.medium,
                    errorBuilder: (_, _, _) => SizedBox.square(
                      dimension: 34,
                      child: ColoredBox(color: p.surfaceAlt),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.game.name,
                      style: t.label.copyWith(
                        fontSize: 15,
                        color: on ? p.textPrimary : p.textSecondary,
                      ),
                    ),
                    Text(
                      widget.game.genre,
                      style: t.caption.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The game's poster and a play button, before it plays.
class _Poster extends StatelessWidget {
  const _Poster({
    super.key,
    required this.game,
    required this.hover,
    required this.opensTab,
    required this.onHover,
    required this.onPlay,
  });

  final SiteGame game;
  final bool hover;

  /// Playing opens the game in its own tab.
  final bool opensTab;
  final ValueChanged<bool> onHover;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.type;
    return Semantics(
      button: true,
      label: opensTab
          ? 'Play ${game.name} in a new tab'
          : 'Play ${game.name} here',
      image: true,
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onPlay,
          onHover: onHover,
          mouseCursor: SystemMouseCursors.click,
          child: Stack(
            fit: StackFit.expand,
            children: [
              AnimatedScale(
                scale: hover ? 1.02 : 1,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
                child: Image.asset(
                  game.poster.asset,
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.medium,
                  frameBuilder: fadeInImage,
                  errorBuilder: (_, _, _) => ColoredBox(color: p.surfaceAlt),
                ),
              ),
              AnimatedOpacity(
                opacity: hover ? 0.15 : 0.35,
                duration: const Duration(milliseconds: 200),
                child: const ColoredBox(color: Colors.black),
              ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedScale(
                      scale: hover ? 1.08 : 1,
                      duration: const Duration(milliseconds: 180),
                      child: Container(
                        width: 76,
                        height: 76,
                        decoration: BoxDecoration(
                          color: p.accent,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.4),
                              blurRadius: 30,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.play_arrow_rounded,
                          size: 46,
                          color: p.onAccent,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            opensTab
                                ? 'Play ${game.name}'
                                : 'Play ${game.name} here',
                            style: t.label.copyWith(
                              fontSize: 13.5,
                              color: Colors.white,
                            ),
                          ),
                          if (opensTab) ...[
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.north_east_rounded,
                              size: 14,
                              color: Colors.white,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What the game is: its genre, name, what is in it and its tags.
class _About extends StatelessWidget {
  const _About({required this.game});

  final SiteGame game;

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Eyebrow(game.genre),
        const SizedBox(height: 8),
        Text(game.name, style: t.h3),
        const SizedBox(height: 10),
        Text('${game.tagline} ${game.description}', style: t.bodySmall),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [for (final tag in game.tags) Pill(label: tag, dot: false)],
        ),
      ],
    );
  }
}
