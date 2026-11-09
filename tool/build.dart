// Builds the site for Firebase Hosting, with just_web_shell:
//
//   dart run tool/build.dart [--stage all|flutter|static] [--no-wasm]
//                            [--base-url https://preview.example.com]
//
// 1. flutter: `flutter build web` into build/web (WebAssembly, with
//    JavaScript for browsers without it; no service worker).
// 2. static: turns its index.html into a page per route (index.html,
//    features.html, docs/<id>.html…), each with its own <head> and the
//    content it shows before Flutter's first frame, plus 404.html,
//    sitemap.xml, robots.txt and the pages' fonts (lib/site_builder), and
//    writes the hosting rules into firebase.json.
//
// Then: firebase deploy --only hosting
import 'dart:io';

import 'package:just_game_engine_site/app/core/constants/site_pages.dart';
import 'package:just_game_engine_site/site_builder/static_site.dart';
import 'package:just_web_shell/build.dart';

Future<void> main(List<String> args) async {
  exitCode = await ShellBuild(
    site: SitePages.identity,
    pages: (site, template) => EngineSite(
      site: site,
      template: template,
      fonts: loadWebFonts(
        'lib/site_builder/fonts',
        EngineSite.fontFaces,
        extras: EngineSite.fontLicences,
      ),
    ).shell(),
    hosting: EngineSite.hosting,
  ).run(args);
}
