/// The site's colours as ARGB ints, for the static pages' CSS. The same
/// values as `AppPalette.dark` and `AppPalette.light` (a test keeps them in
/// step), named after its fields.
abstract final class ShellPalette {
  static const dark = <String, int>{
    'bg': 0xFF080B17,
    'bgElevated': 0xFF0E1224,
    'surface': 0xFF121729,
    'surfaceAlt': 0xFF192036,
    'border': 0xFF232B42,
    'borderStrong': 0xFF343E5C,
    'textPrimary': 0xFFEEF0F7,
    'textSecondary': 0xFFA6ACC2,
    'textMuted': 0xFF727A96,
    'accent': 0xFFF5746F,
    'accentText': 0xFFF5746F,
    'onAccent': 0xFF1C0F10,
    'success': 0xFF4ADE80,
    'warning': 0xFFFBBF24,
    'info': 0xFF7AB8FF,
    'codeBg': 0xFF0B0F1D,
    'codeHeader': 0xFF111628,
    'codeBorder': 0xFF232B42,
    'codeText': 0xFFE4E7F2,
    'codeMuted': 0xFF6C7491,
  };

  static const light = <String, int>{
    'bg': 0xFFF7F7FA,
    'bgElevated': 0xFFFFFFFF,
    'surface': 0xFFFFFFFF,
    'surfaceAlt': 0xFFF1F2F7,
    'border': 0xFFE3E5EE,
    'borderStrong': 0xFFCBD0DE,
    'textPrimary': 0xFF11131C,
    'textSecondary': 0xFF4A5068,
    'textMuted': 0xFF737995,
    'accent': 0xFFEF5F59,
    'accentText': 0xFFC63A33,
    'onAccent': 0xFF1C0F10,
    'success': 0xFF15803D,
    'warning': 0xFFB45309,
    'info': 0xFF1D6FD1,
    'codeBg': 0xFF0E1224,
    'codeHeader': 0xFF141A30,
    'codeBorder': 0xFF1E2640,
    'codeText': 0xFFE4E7F2,
    'codeMuted': 0xFF7A82A0,
  };

  /// [argb] as a CSS hex colour, `#F5746F`.
  static String hex(int argb) =>
      '#${(argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

  /// [argb] as `rgba(…)` with [alpha] from 0 to 1.
  static String rgba(int argb, double alpha) =>
      'rgba(${(argb >> 16) & 0xFF},${(argb >> 8) & 0xFF},${argb & 0xFF},'
      '$alpha)';

  /// [colors] as CSS custom properties: `--bg:#080B17;…`.
  static String vars(Map<String, int> colors) => [
    for (final MapEntry(:key, :value) in colors.entries)
      '--${_kebab(key)}:${hex(value)}',
  ].join(';');

  static String _kebab(String name) =>
      name.replaceAllMapped(RegExp('[A-Z]'), (m) => '-${m[0]!.toLowerCase()}');
}
