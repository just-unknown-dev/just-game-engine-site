import 'package:just_web_shell/just_web_shell.dart';

import '../constants/site_pages.dart';

/// What `<head>` should say on the page at [path]: the same words the
/// static page builder wrote into that page's HTML. A path the site
/// doesn't have gets the "not found" page's, kept out of search results.
PageHead headFor(String path) {
  final page = SitePages.forPath(path);
  final copy = page ?? SitePages.notFound;
  return PageHead(
    path: copy.path,
    title: copy.title,
    description: copy.description,
    noindex: page == null,
  );
}

/// Keeps `<head>` right as the visitor moves between pages inside the app
/// (each page's HTML arrives with its own; after that Flutter changes pages
/// without loading HTML). Off the web it does nothing.
void syncHead(String path) => applyHead(SitePages.identity, headFor(path));
