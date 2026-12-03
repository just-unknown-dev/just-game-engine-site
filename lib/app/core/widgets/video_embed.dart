import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../constants/site_pages.dart';
import '../services/analytics.dart';
import '../theme/app_palette.dart';
import '../theme/app_type.dart';
import '../utils/open_link.dart';
import 'motion.dart';
import 'video_frame_stub.dart'
    if (dart.library.js_interop) 'video_frame_web.dart'
    as impl;

/// A YouTube video that costs nothing until it is played: its thumbnail
/// (served by this site) with a play button, swapped for YouTube's player
/// only on a click, then its chapters, each playing from where it starts.
/// Off the web, playing opens YouTube.
class VideoEmbed extends StatefulWidget {
  const VideoEmbed({super.key, required this.video, this.radius = 14});

  final SiteVideo video;
  final double radius;

  @override
  State<VideoEmbed> createState() => _VideoEmbedState();
}

class _VideoEmbedState extends State<VideoEmbed> {
  /// Where the player started; null before it plays.
  int? _start;
  bool _hover = false;

  void _play([int start = 0]) {
    final video = widget.video;
    Analytics.log('video_play', {'video': video.id, 'start': start});
    if (!kIsWeb) {
      openLink(context, video.watchAt(start));
      return;
    }
    setState(() => _start = start);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final video = widget.video;
    final start = _start;

    final frame = AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(widget.radius),
        border: Border.all(
          color: _hover ? p.accent.withValues(alpha: 0.6) : p.border,
        ),
        boxShadow: [
          BoxShadow(
            color: p.accent.withValues(alpha: p.isDark ? 0.18 : 0.14),
            blurRadius: 80,
            spreadRadius: 2,
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: p.isDark ? 0.35 : 0.10),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.radius - 1),
        child: AspectRatio(
          aspectRatio: video.thumbnail.width / video.thumbnail.height,
          child: start == null
              ? _Poster(
                  video: video,
                  hover: _hover,
                  onHover: (h) => setState(() => _hover = h),
                  onPlay: _play,
                )
              : HtmlElementView.fromTagName(
                  // A new player for each chapter picked.
                  key: ValueKey(start),
                  tagName: 'iframe',
                  onElementCreated: (element) => impl.configureVideoFrame(
                    element,
                    src: video.playerUrl(start: start),
                    title: video.title,
                  ),
                ),
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        frame,
        if (video.chapters.isNotEmpty) ...[
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in video.chapters)
                _Chip(
                  time: clockTime(c.start),
                  label: c.title,
                  onTap: () => _play(c.start),
                ),
              _Chip(
                label: 'Watch on YouTube',
                trailing: Icons.north_east_rounded,
                onTap: () => openLink(context, video.watchUrl),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// The thumbnail, a play button and the length, before the video plays.
class _Poster extends StatelessWidget {
  const _Poster({
    required this.video,
    required this.hover,
    required this.onHover,
    required this.onPlay,
  });

  final SiteVideo video;
  final bool hover;
  final ValueChanged<bool> onHover;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      button: true,
      label: 'Play the video: ${video.title}',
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
                  video.thumbnail.asset,
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.medium,
                  frameBuilder: fadeInImage,
                  errorBuilder: (_, _, _) => ColoredBox(color: p.surfaceAlt),
                ),
              ),
              Center(
                child: AnimatedScale(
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
              ),
              Positioned(
                right: 12,
                bottom: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.75),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    video.length,
                    style: context.type.label.copyWith(
                      fontSize: 13,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A chapter (its [time] and [label]) or a link, as a small rounded chip.
class _Chip extends StatefulWidget {
  const _Chip({
    required this.label,
    required this.onTap,
    this.time,
    this.trailing,
  });

  final String label;
  final VoidCallback onTap;
  final String? time;
  final IconData? trailing;

  @override
  State<_Chip> createState() => _ChipState();
}

class _ChipState extends State<_Chip> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.type;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: widget.onTap,
        onHover: (h) => setState(() => _hover = h),
        borderRadius: BorderRadius.circular(999),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: _hover ? p.surfaceAlt : p.surface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: _hover ? p.accent.withValues(alpha: 0.5) : p.border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.time case final time?) ...[
                Text(
                  time,
                  style: t.label.copyWith(fontSize: 13.5, color: p.accentText),
                ),
                const SizedBox(width: 8),
              ],
              Text(
                widget.label,
                style: t.bodySmall.copyWith(
                  fontSize: 13.5,
                  height: 1.3,
                  color: p.textPrimary,
                ),
              ),
              if (widget.trailing case final icon?) ...[
                const SizedBox(width: 6),
                Icon(icon, size: 14, color: p.textSecondary),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
