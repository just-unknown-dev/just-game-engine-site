import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

/// Firebase Analytics, best-effort. Firebase starts in the background so it
/// never holds up the first frame (see `main.dart`); events logged before it
/// is ready wait for it, and none are sent when it never starts (tests).
abstract final class Analytics {
  static Future<void>? _ready;

  /// Called once, with Firebase's start-up.
  static void startWith(Future<void> firebase) => _ready = firebase;

  /// A page view.
  static void screen(String name, [Map<String, Object> extra = const {}]) =>
      log('screen_view', {'screen_name': name, ...extra});

  static void log(String name, [Map<String, Object>? parameters]) {
    final ready = _ready;
    if (ready == null) return;
    ready
        .then(
          (_) => FirebaseAnalytics.instance.logEvent(
            name: name,
            parameters: parameters,
          ),
        )
        .catchError((Object e) => debugPrint('Analytics: $e'));
  }
}
