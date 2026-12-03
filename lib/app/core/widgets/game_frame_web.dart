import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Points the `<iframe>` Flutter created at the game at [src]: allowed to
/// play sound (the visitor just clicked), read gamepads and go full screen,
/// and given the keyboard once it loads, so keys reach the game without a
/// second click.
void configureGameFrame(
  Object element, {
  required String src,
  required String title,
}) {
  final frame = element as web.HTMLIFrameElement;
  frame
    ..src = src
    ..title = title
    ..allow = 'autoplay; fullscreen; gamepad'
    ..allowFullscreen = true
    ..referrerPolicy = 'strict-origin-when-cross-origin';
  frame.style
    ..border = 'none'
    ..display = 'block'
    ..width = '100%'
    ..height = '100%';
  frame.addEventListener('load', ((web.Event _) => _focus(frame)).toJS);
}

/// Shows the game's `<iframe>` full screen, and keeps the keyboard in it.
void showFullScreen(Object element) {
  final frame = element as web.HTMLIFrameElement;
  frame.requestFullscreen().toDart.ignore();
  _focus(frame);
}

void _focus(web.HTMLIFrameElement frame) {
  try {
    frame.focus();
    frame.contentWindow?.focus();
  } catch (_) {
    // A browser that refuses leaves the game a click away from the keys.
  }
}
