import 'package:web/web.dart' as web;

/// Points the `<iframe>` Flutter created at [src]: YouTube's player, allowed
/// to autoplay (the visitor just clicked) and to go full screen.
void configureVideoFrame(
  Object element, {
  required String src,
  required String title,
}) {
  final frame = element as web.HTMLIFrameElement;
  frame
    ..src = src
    ..title = title
    ..allow =
        'accelerometer; autoplay; clipboard-write; encrypted-media; '
        'gyroscope; picture-in-picture; web-share; fullscreen'
    ..allowFullscreen = true
    ..referrerPolicy = 'strict-origin-when-cross-origin';
  frame.style
    ..border = 'none'
    ..width = '100%'
    ..height = '100%';
}
