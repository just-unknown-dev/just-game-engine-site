import 'package:flutter/widgets.dart';

/// How the site moves: pages and their content arriving, images appearing.
abstract final class Motion {
  /// A new page's content rising into place.
  static const pageIn = Duration(milliseconds: 360);

  /// Going back: the page fades out over the one below.
  static const pageOut = Duration(milliseconds: 200);

  /// A docs article replacing the one before.
  static const contentIn = Duration(milliseconds: 300);

  /// An image fading in once it has decoded.
  static const imageIn = Duration(milliseconds: 280);

  /// How far content rises as it arrives.
  static const rise = 14.0;

  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;
}

/// The router's page transition.
///
/// A new page is opaque from its first frame, so the nav bar, the same on
/// every page, holds still while the content below it rises in
/// ([PageEnter]). Going back, the page fades out over the one below.
Widget pageTransition(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) => _PageFade(animation: animation, child: child);

class _PageFade extends StatefulWidget {
  const _PageFade({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  State<_PageFade> createState() => _PageFadeState();
}

class _PageFadeState extends State<_PageFade> {
  late CurvedAnimation _opacity;

  @override
  void initState() {
    super.initState();
    _opacity = _curve(widget.animation);
  }

  // Forward: fully opaque once it starts. Reverse: an ease-in fade.
  static CurvedAnimation _curve(Animation<double> parent) => CurvedAnimation(
    parent: parent,
    curve: const Threshold(0),
    reverseCurve: Curves.easeIn,
  );

  @override
  void didUpdateWidget(_PageFade old) {
    super.didUpdateWidget(old);
    if (old.animation != widget.animation) {
      _opacity.dispose();
      _opacity = _curve(widget.animation);
    }
  }

  @override
  void dispose() {
    _opacity.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      FadeTransition(opacity: _opacity, child: widget.child);
}

/// Makes [child], a page's content, rise into place as its route arrives
/// ([pageTransition]). The page a visit starts on is already in place.
class PageEnter extends StatelessWidget {
  const PageEnter({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final animation = ModalRoute.of(context)?.animation;
    if (animation == null || Motion.reduced(context)) return child;
    return _Rise(animation: animation, child: child);
  }
}

/// Shows [child]; when its key changes, the new one rises into place. The
/// old one goes at once, so two never overlap. The first child shows as is.
class RiseSwitcher extends StatelessWidget {
  const RiseSwitcher({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: Motion.reduced(context) ? Duration.zero : Motion.contentIn,
      layoutBuilder: (current, _) => current ?? const SizedBox.shrink(),
      transitionBuilder: (child, animation) =>
          _Rise(animation: animation, child: child),
      child: child,
    );
  }
}

/// Fades [child] in over the first part of [animation] while it rises
/// [Motion.rise] pixels into place.
class _Rise extends AnimatedWidget {
  const _Rise({required Animation<double> animation, required this.child})
    : super(listenable: animation);

  final Widget child;

  static const _fade = Interval(0, 0.6, curve: Curves.easeOut);
  static const _move = Curves.easeOutCubic;

  // Always the same two wrappers, so the page below keeps its state; at
  // rest (opaque, unmoved) they add no layers.
  @override
  Widget build(BuildContext context) {
    final t = (listenable as Animation<double>).value;
    return Opacity(
      opacity: _fade.transform(t),
      child: Transform.translate(
        offset: Offset(0, Motion.rise * (1 - _move.transform(t))),
        child: child,
      ),
    );
  }
}

/// An [Image.frameBuilder] that fades an image in once it has decoded,
/// rather than have it pop in. An image already in memory shows at once.
Widget fadeInImage(
  BuildContext context,
  Widget child,
  int? frame,
  bool wasSynchronouslyLoaded,
) {
  if (wasSynchronouslyLoaded) return child;
  return AnimatedOpacity(
    opacity: frame == null ? 0 : 1,
    duration: Motion.imageIn,
    curve: Curves.easeOut,
    child: child,
  );
}
