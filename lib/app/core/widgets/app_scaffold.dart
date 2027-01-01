import 'package:flutter/material.dart';

import 'app_footer.dart';
import 'app_nav_bar.dart';
import 'motion.dart';
import 'smooth_scroll.dart';

/// A page: the nav bar fixed at the top, then [children] and the footer in
/// one scroll view, which glides with the wheel and scrolls with the keys.
/// Its text can be selected and copied.
class AppScaffold extends StatefulWidget {
  const AppScaffold({super.key, required this.children, this.controller});

  final List<Widget> children;

  /// The page's scroll controller; a [SmoothScrollController] keeps the
  /// wheel smooth. One is made when none is given.
  final ScrollController? controller;

  @override
  State<AppScaffold> createState() => AppScaffoldState();
}

class AppScaffoldState extends State<AppScaffold> {
  SmoothScrollController? _own;

  /// While true, every section is built, not only those near the view.
  bool _buildAll = false;

  ScrollController get _controller =>
      widget.controller ?? (_own ??= SmoothScrollController());

  /// Glides the page until the section [target] keys is at the top.
  ///
  /// Sections build only a screen ahead of the view, so one further down
  /// has no place yet: the page then builds all of them for the glide, and
  /// goes back to building only what is near once it ends.
  Future<void> reveal(GlobalKey target) async {
    if (target.currentContext == null) {
      setState(() => _buildAll = true);
      await WidgetsBinding.instance.endOfFrame;
    }
    try {
      final section = target.currentContext;
      if (!mounted || section == null || !section.mounted) return;
      await Scrollable.ensureVisible(
        section,
        duration: Motion.reduced(context)
            ? Duration.zero
            : const Duration(milliseconds: 600),
        curve: Curves.easeInOutCubic,
      );
    } finally {
      if (mounted && _buildAll) setState(() => _buildAll = false);
    }
  }

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Scaffold(
      body: Column(
        children: [
          const AppNavBar(),
          Expanded(
            child: KeyboardScrollable(
              controller: controller,
              // Every word on the page selects and copies, as on any web
              // page. Clicking it focuses the selection area, which sits
              // below the page's scroll controller so the keys still scroll.
              child: SelectionArea(
                // The page is built when it is laid out, not before. A page
                // opened under another one (the home page under a link
                // followed at start-up) is never laid out until it shows,
                // and text on it would ask the selection area for a place
                // on screen it does not have yet.
                child: LayoutBuilder(
                  builder: (context, _) => PageEnter(
                    child: CustomScrollView(
                      controller: controller,
                      // Sections build a screen before they scroll into
                      // view, so their images are in by the time they show.
                      scrollCacheExtent: _buildAll
                          ? const ScrollCacheExtent.pixels(1e6)
                          : const ScrollCacheExtent.viewport(1),
                      slivers: [
                        SliverList.list(children: widget.children),
                        const SliverFillRemaining(
                          hasScrollBody: false,
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: AppFooter(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
