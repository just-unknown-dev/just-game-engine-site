import 'package:flutter/material.dart';

import 'app_footer.dart';
import 'app_nav_bar.dart';
import 'motion.dart';
import 'smooth_scroll.dart';

/// A page: the nav bar fixed at the top, then [children] and the footer in
/// one scroll view, which glides with the wheel and scrolls with the keys.
class AppScaffold extends StatefulWidget {
  const AppScaffold({super.key, required this.children, this.controller});

  final List<Widget> children;

  /// The page's scroll controller; a [SmoothScrollController] keeps the
  /// wheel smooth. One is made when none is given.
  final ScrollController? controller;

  @override
  State<AppScaffold> createState() => _AppScaffoldState();
}

class _AppScaffoldState extends State<AppScaffold> {
  SmoothScrollController? _own;

  ScrollController get _controller =>
      widget.controller ?? (_own ??= SmoothScrollController());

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
              child: PageEnter(
                child: CustomScrollView(
                  controller: controller,
                  // Sections build a screen before they scroll into view,
                  // so their images are in by the time they show.
                  scrollCacheExtent: const ScrollCacheExtent.viewport(1),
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
        ],
      ),
    );
  }
}
