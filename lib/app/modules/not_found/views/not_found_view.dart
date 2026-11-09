import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/site_pages.dart';
import '../../../core/services/analytics.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/layout.dart';

/// Any path the site doesn't have. The server answers it with `404.html`,
/// which says the same.
@RoutePage()
class NotFoundView extends StatefulWidget {
  const NotFoundView({super.key});

  @override
  State<NotFoundView> createState() => _NotFoundViewState();
}

class _NotFoundViewState extends State<NotFoundView> {
  @override
  void initState() {
    super.initState();
    Analytics.screen('not_found');
  }

  @override
  Widget build(BuildContext context) {
    const copy = SitePages.notFound;
    final compact = context.isMobileOrSmaller;
    return AppScaffold(
      children: [
        GlowBackdrop(
          child: PageSection(
            top: compact ? 64 : 120,
            bottom: compact ? 64 : 120,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeading(
                  eyebrow: copy.eyebrow,
                  title: copy.heading,
                  subtitle: copy.lede,
                  large: true,
                ),
                const SizedBox(height: 30),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: AppButton.forLinks(copy.actions),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
