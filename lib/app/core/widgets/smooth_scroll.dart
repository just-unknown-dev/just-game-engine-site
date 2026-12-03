import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// A [ScrollController] whose view glides when a mouse wheel turns, the way
/// browsers scroll their own pages, instead of jumping a notch (~100px) per
/// frame. Trackpads, touch, the keys and the scrollbar scroll as before:
/// trackpads already send small, eased steps.
class SmoothScrollController extends ScrollController {
  SmoothScrollController({
    super.initialScrollOffset,
    super.keepScrollOffset,
    super.debugLabel,
  }) {
    _WheelTracker.acquire();
  }

  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) {
    return _SmoothScrollPosition(
      physics: physics,
      context: context,
      initialPixels: initialScrollOffset,
      keepScrollOffset: keepScrollOffset,
      oldPosition: oldPosition,
      debugLabel: debugLabel,
    );
  }

  @override
  void dispose() {
    _WheelTracker.release();
    super.dispose();
  }
}

/// Lets the arrow, Page Up/Down and space keys scroll [controller]'s view
/// before anything on the page has focus. Flutter scrolls the view around
/// the focused widget, or else the [PrimaryScrollController]; this gives
/// the page both.
class KeyboardScrollable extends StatelessWidget {
  const KeyboardScrollable({
    super.key,
    required this.controller,
    required this.child,
  });

  final ScrollController controller;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return PrimaryScrollController(
      controller: controller,
      // Only the keys use it: no scroll view below attaches by itself.
      automaticallyInheritForPlatforms: const {},
      child: Focus(
        autofocus: true,
        skipTraversal: true,
        includeSemantics: false,
        child: child,
      ),
    );
  }
}

/// Which kind of device sent the scroll event being handled.
///
/// A scroll view applies a wheel event in the gesture binding's own handler,
/// after every widget under the pointer has seen it; that handler runs the
/// global pointer routes first, so this route sees each event just before
/// the scroll it causes.
abstract final class _WheelTracker {
  static int _users = 0;
  static PointerDeviceKind? lastKind;

  static void acquire() {
    if (_users++ == 0) {
      GestureBinding.instance.pointerRouter.addGlobalRoute(_track);
    }
  }

  static void release() {
    if (--_users == 0) {
      GestureBinding.instance.pointerRouter.removeGlobalRoute(_track);
      lastKind = null;
    }
  }

  static void _track(PointerEvent event) {
    if (event is PointerScrollEvent) lastKind = event.kind;
  }
}

class _SmoothScrollPosition extends ScrollPositionWithSingleContext {
  _SmoothScrollPosition({
    required super.physics,
    required super.context,
    super.initialPixels,
    super.keepScrollOffset,
    super.oldPosition,
    super.debugLabel,
  });

  /// Smaller steps come from high-resolution wheels and from trackpads the
  /// browser can't tell apart (Firefox): they are smooth already.
  static const _minWheelStep = 30.0;

  @override
  void pointerScroll(double delta) {
    final wheel =
        _WheelTracker.lastKind == PointerDeviceKind.mouse &&
        delta.abs() >= _minWheelStep;
    if (!wheel) {
      super.pointerScroll(delta);
      return;
    }
    // A notch mid-glide moves the glide's end, so quick turns add up.
    final current = activity;
    final from = current is _WheelScrollActivity ? current.target : pixels;
    final target = clampDouble(from + delta, minScrollExtent, maxScrollExtent);
    if (current is _WheelScrollActivity) {
      current.target = target;
      return;
    }
    if (target == pixels) return;
    updateUserScrollDirection(
      delta > 0 ? ScrollDirection.reverse : ScrollDirection.forward,
    );
    beginActivity(
      _WheelScrollActivity(this, target: target, vsync: context.vsync),
    );
  }
}

/// Glides the position to [target]: each frame covers the same share of the
/// distance left, so it starts quick and settles gently, and a new notch
/// that moves [target] speeds it up without a jolt.
class _WheelScrollActivity extends ScrollActivity {
  _WheelScrollActivity(
    super.delegate, {
    required this.target,
    required TickerProvider vsync,
  }) {
    _ticker = vsync.createTicker(_tick)..start();
  }

  double target;
  late final Ticker _ticker;

  // The first tick (at zero) moves as if one 60 Hz frame had passed, so the
  // glide starts on the frame the notch arrives.
  Duration _last = const Duration(microseconds: -16667);
  double _velocity = 0;

  /// The glide's time constant: 95% of the way there after 3 × this.
  static const _tau = 0.065;

  ScrollPosition get _position => delegate as ScrollPosition;

  void _tick(Duration elapsed) {
    final dt = math.max((elapsed - _last).inMicroseconds / 1e6, 0.0);
    _last = elapsed;
    final position = _position;
    // The content can change size mid-glide (sections build as they near).
    final goal = clampDouble(
      target,
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    final left = goal - position.pixels;
    final step = left * (1 - math.exp(-dt / _tau));
    _velocity = dt > 0 ? step / dt : 0;
    // Within half a pixel, it lands and stops.
    final arrived = (left - step).abs() < 0.5;
    final overscroll = delegate.setPixels(
      arrived ? goal : position.pixels + step,
    );
    if (arrived || overscroll != 0.0) delegate.goIdle();
  }

  @override
  double get velocity => _velocity;

  @override
  bool get isScrolling => true;

  // Hover and clicks keep working while it glides, as on a browser's page.
  @override
  bool get shouldIgnorePointer => false;

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }
}
