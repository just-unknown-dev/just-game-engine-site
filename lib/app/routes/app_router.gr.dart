// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'app_router.dart';

/// generated route for
/// [CliView]
class CliRoute extends PageRouteInfo<void> {
  const CliRoute({List<PageRouteInfo>? children})
    : super(CliRoute.name, initialChildren: children);

  static const String name = 'CliRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const CliView();
    },
  );
}

/// generated route for
/// [DocsView]
class DocsRoute extends PageRouteInfo<DocsRouteArgs> {
  DocsRoute({Key? key, String? section, List<PageRouteInfo>? children})
    : super(
        DocsRoute.name,
        args: DocsRouteArgs(key: key, section: section),
        rawPathParams: {'section': section},
        initialChildren: children,
      );

  static const String name = 'DocsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<DocsRouteArgs>(
        orElse: () => DocsRouteArgs(section: pathParams.optString('section')),
      );
      return DocsView(key: args.key, section: args.section);
    },
  );
}

class DocsRouteArgs {
  const DocsRouteArgs({this.key, this.section});

  final Key? key;

  final String? section;

  @override
  String toString() {
    return 'DocsRouteArgs{key: $key, section: $section}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! DocsRouteArgs) return false;
    return key == other.key && section == other.section;
  }

  @override
  int get hashCode => key.hashCode ^ section.hashCode;
}

/// generated route for
/// [EditorView]
class EditorRoute extends PageRouteInfo<void> {
  const EditorRoute({List<PageRouteInfo>? children})
    : super(EditorRoute.name, initialChildren: children);

  static const String name = 'EditorRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const EditorView();
    },
  );
}

/// generated route for
/// [FeaturesView]
class FeaturesRoute extends PageRouteInfo<void> {
  const FeaturesRoute({List<PageRouteInfo>? children})
    : super(FeaturesRoute.name, initialChildren: children);

  static const String name = 'FeaturesRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const FeaturesView();
    },
  );
}

/// generated route for
/// [HomeView]
class HomeRoute extends PageRouteInfo<void> {
  const HomeRoute({List<PageRouteInfo>? children})
    : super(HomeRoute.name, initialChildren: children);

  static const String name = 'HomeRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const HomeView();
    },
  );
}

/// generated route for
/// [NotFoundView]
class NotFoundRoute extends PageRouteInfo<void> {
  const NotFoundRoute({List<PageRouteInfo>? children})
    : super(NotFoundRoute.name, initialChildren: children);

  static const String name = 'NotFoundRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const NotFoundView();
    },
  );
}

/// generated route for
/// [RoadmapView]
class RoadmapRoute extends PageRouteInfo<void> {
  const RoadmapRoute({List<PageRouteInfo>? children})
    : super(RoadmapRoute.name, initialChildren: children);

  static const String name = 'RoadmapRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const RoadmapView();
    },
  );
}

/// generated route for
/// [TemplatesView]
class TemplatesRoute extends PageRouteInfo<void> {
  const TemplatesRoute({List<PageRouteInfo>? children})
    : super(TemplatesRoute.name, initialChildren: children);

  static const String name = 'TemplatesRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const TemplatesView();
    },
  );
}
