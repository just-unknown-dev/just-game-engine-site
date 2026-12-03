import 'package:flutter/material.dart';

import '../constants/site_pages.dart';
import '../theme/app_palette.dart';
import '../theme/app_type.dart';
import '../utils/open_link.dart';

enum AppButtonKind { primary, secondary }

/// The site's buttons: coral [AppButtonKind.primary] and outlined
/// [AppButtonKind.secondary].
///
/// Give [url] to make it a link: a site path (`/docs/...`) navigates, any
/// other url opens in a new tab and gets the ↗ arrow.
///
/// Hover and focus ease its colours in; a press sinks it slightly.
class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.url,
    this.kind = AppButtonKind.primary,
    this.icon,
    this.trailingIcon,
    this.compact = false,
  });

  const AppButton.secondary({
    super.key,
    required this.label,
    this.onPressed,
    this.url,
    this.icon,
    this.trailingIcon,
    this.compact = false,
  }) : kind = AppButtonKind.secondary;

  final String label;
  final VoidCallback? onPressed;
  final String? url;
  final AppButtonKind kind;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool compact;

  /// A button for each of [links]: the primary one filled, with
  /// [primaryIcon] after its label, the rest outlined.
  static List<Widget> forLinks(
    List<SiteLink> links, {
    IconData? primaryIcon,
  }) => [
    for (final l in links)
      l.primary
          ? AppButton(label: l.label, url: l.href, trailingIcon: primaryIcon)
          : AppButton.secondary(label: l.label, url: l.href),
  ];

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  /// The button's hovered, focused and pressed states, which this widget's
  /// own animated fill and border follow.
  final _states = WidgetStatesController();

  @override
  void initState() {
    super.initState();
    _states.addListener(_statesChanged);
  }

  void _statesChanged() => setState(() {});

  @override
  void dispose() {
    _states
      ..removeListener(_statesChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final primary = widget.kind == AppButtonKind.primary;
    final url = widget.url;
    final compact = widget.compact;
    final external = url != null && isExternal(url);
    final trailing =
        widget.trailingIcon ?? (external ? Icons.north_east_rounded : null);
    final fg = primary ? p.onAccent : p.textPrimary;

    final states = _states.value;
    final lit =
        states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.focused);
    final pressed = states.contains(WidgetState.pressed);
    final radius = BorderRadius.circular(10);
    final fill = primary
        ? (lit ? Color.lerp(p.accent, Colors.white, 0.14)! : p.accent)
        : (lit ? p.surfaceAlt : p.surface.withValues(alpha: 0.4));

    final style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(0, compact ? 40 : 48)),
      padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: compact ? 16 : 22),
      ),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: radius),
      ),
      // The fill and border are drawn around the button, where they can ease.
      backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
      foregroundColor: WidgetStatePropertyAll(fg),
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      textStyle: WidgetStatePropertyAll(
        context.type.label.copyWith(fontSize: compact ? 14 : 15),
      ),
      elevation: const WidgetStatePropertyAll(0),
      mouseCursor: const WidgetStatePropertyAll(SystemMouseCursors.click),
    );

    return AnimatedScale(
      scale: pressed ? 0.97 : 1,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        decoration: BoxDecoration(color: fill, borderRadius: radius),
        // In front, so the border adds no size: both kinds stay as tall.
        foregroundDecoration: primary
            ? null
            : BoxDecoration(
                borderRadius: radius,
                border: Border.all(
                  color: lit ? p.accent.withValues(alpha: 0.7) : p.borderStrong,
                ),
              ),
        child: TextButton(
          statesController: _states,
          style: style,
          onPressed:
              widget.onPressed ??
              (url == null ? null : () => openLink(context, url)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, size: 18, color: fg),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(widget.label, overflow: TextOverflow.ellipsis),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 8),
                Icon(trailing, size: 16, color: fg),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A coral text link with an arrow, for "Read the docs →" style links.
class ArrowLink extends StatefulWidget {
  const ArrowLink({super.key, required this.label, required this.url});

  final String label;
  final String url;

  @override
  State<ArrowLink> createState() => _ArrowLinkState();
}

class _ArrowLinkState extends State<ArrowLink> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final external = isExternal(widget.url);
    return Semantics(
      link: true,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: GestureDetector(
          onTap: () => openLink(context, widget.url),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.label,
                style: context.type.label.copyWith(
                  fontSize: 14,
                  color: p.accentText,
                ),
              ),
              AnimatedPadding(
                duration: const Duration(milliseconds: 160),
                padding: EdgeInsets.only(left: _hover ? 8 : 5),
                child: Icon(
                  external
                      ? Icons.north_east_rounded
                      : Icons.arrow_forward_rounded,
                  size: 15,
                  color: p.accentText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
