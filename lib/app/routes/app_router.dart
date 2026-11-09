import 'package:auto_route/auto_route.dart';
import 'package:flutter/foundation.dart';

import '../core/constants/docs/docs_index.dart';
import '../core/constants/site_pages.dart';
import '../modules/cli/views/cli_view.dart';
import '../modules/docs/views/docs_view.dart';
import '../modules/editor/views/editor_view.dart';
import '../modules/features/views/features_view.dart';
import '../modules/home/views/home_view.dart';
import '../modules/not_found/views/not_found_view.dart';
import '../modules/roadmap/views/roadmap_view.dart';

part 'app_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'View,Route')
class AppRouter extends RootStackRouter {
  @override
  RouteType get defaultRouteType => RouteType.custom(
    transitionsBuilder: TransitionsBuilders.fadeIn,
    duration: const Duration(milliseconds: 180),
    reverseDuration: const Duration(milliseconds: 120),
  );

  @override
  List<AutoRoute> get routes => [
    AutoRoute(
      page: HomeRoute.page,
      path: '/',
      initial: true,
      title: (_, _) => SitePages.home.title,
    ),
    AutoRoute(
      page: FeaturesRoute.page,
      path: '/features',
      title: (_, _) => SitePages.features.title,
    ),
    AutoRoute(
      page: EditorRoute.page,
      path: '/editor',
      title: (_, _) => SitePages.editor.title,
    ),
    AutoRoute(
      page: CliRoute.page,
      path: '/cli',
      title: (_, _) => SitePages.cli.title,
    ),
    RedirectRoute(path: '/docs', redirectTo: '/docs/introduction'),
    AutoRoute(
      page: DocsRoute.page,
      path: '/docs/:section',
      title: (_, data) => SitePages.doc(
        DocsIndex.byId(data.params.optString('section') ?? ''),
      ).title,
    ),
    AutoRoute(
      page: RoadmapRoute.page,
      path: '/roadmap',
      title: (_, _) => SitePages.roadmap.title,
    ),
    RedirectRoute(path: '/examples', redirectTo: '/'),
    AutoRoute(
      page: NotFoundRoute.page,
      path: '*',
      title: (_, _) => SitePages.notFound.title,
    ),
  ];
}
