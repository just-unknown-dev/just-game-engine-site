// Syncs the site's docs from the guides the engine ships (doc/guides/ in
// the just_game_engine package):
//
//     dart run tool/sync_docs.dart [--from <folder>] [--site <url>]
//
// It writes:
// - lib/app/core/constants/docs/docs_pages.g.dart: the docs pages;
// - web/docs/<slug>.md: each guide as Markdown, next to the page /docs/<slug>;
// - web/llms.txt and web/llms-full.txt, for AI tools (https://llmstxt.org),
//   as the engine's tool/llms_txt.dart writes them.
//
// --from is the just_game_engine package (or its doc/guides folder). By
// default the package is read from the pub cache, at the version
// Versions.engine names in lib/app/core/constants/site.dart; fetch it with
// `dart pub cache add just_game_engine --version <version>`.
//
// A guide the package lists but does not ship keeps the copy in web/docs/
// from the last sync, with a warning. Search keywords are not in the guides:
// they live in lib/app/core/constants/docs/docs_keywords.dart.

import 'dart:io';

const _siteFile = 'lib/app/core/constants/site.dart';
const _pagesFile = 'lib/app/core/constants/docs/docs_pages.g.dart';
const _webDocs = 'web/docs';
const _defaultSite = 'https://engine.justunknown.com';

/// Edits the site makes to a guide: (slug, text, replacement). Each must
/// match exactly once, so the sync fails when the guide changes upstream and
/// the edit can be dropped.
const _siteEdits = <(String, String, String)>[
  // The examples site moved to 2.0 after the guides were written.
  (
    'introduction',
    'was written for 1.x.',
    'shows the engine feature by feature, written for 2.0.',
  ),
  // 2.3.0 shipped its introduction with some of 2.0.0's text. These bring it
  // to the releases that came out with it: engine 2.3.0, editor 0.2.2,
  // CLI 0.3.
  (
    'introduction',
    'the platforms it runs on and where the 2.0 release stands.',
    'the platforms it runs on and where the release stands.',
  ),
  (
    'introduction',
    '2.0.0 is the latest stable release, and these docs are written for it. '
        '2.0 is a breaking release:',
    '2.3.0 is the latest stable release, and these docs are written for it. '
        '2.0 was the breaking release:',
  ),
  (
    'introduction',
    '- **Coming from a 2.0 dev release?** Change the constraint to `^2.0.0`',
    '- **Coming from 2.0, 2.1 or 2.2?** Change the constraint to `^2.3.0` '
        'and the Flutter range to the one above. Scenes load as they are. '
        'Two changes came with 2.1: `SocketComponent` is now '
        '`Socket3DComponent` (scenes saved with the old name still load), '
        'and `Engine.initialize` no longer waits for the audio device.\n'
        '- **Coming from a 2.0 dev release?** Change the constraint to '
        '`^2.3.0`',
  ),
  (
    'introduction',
    'the editor is at 0.1, the CLI at 0.2.',
    'the editor is at 0.2, the CLI at 0.3.',
  ),
  (
    'introduction',
    'documentation/just_game_engine/2.0.0/',
    'documentation/just_game_engine/2.3.0/',
  ),
  // GitHub's main branch is behind the release.
  (
    'introduction',
    'https://github.com/just-unknown-dev/just-game-engine/blob/main/'
        'CHANGELOG.md',
    'https://pub.dev/packages/just_game_engine/changelog',
  ),
  // The invite in the guide has run out.
  (
    'introduction',
    '[discord.gg/VXFxVj4Y](https://discord.gg/VXFxVj4Y)',
    '[discord.gg/NtexTJ9S77](https://discord.gg/NtexTJ9S77)',
  ),
  // The guides 2.2 and 2.3 added are not in its list.
  (
    'introduction',
    '- [Input](/docs/input): ',
    '- [AI characters](/docs/ai): behaviour trees, senses and squads.\n'
        '- [Missions](/docs/missions): objectives, checkpoints, rewards and '
        'a tracker.\n'
        '- [Maps & the way there](/docs/maps): a minimap, a big map, markers '
        'and routes.\n'
        '- [Multiplayer](/docs/multiplayer): the same game on several '
        'devices, over Wi-Fi or the internet.\n'
        '- [Saved games](/docs/saves): slots, autosaves and checkpoints.\n'
        '- [Input](/docs/input): ',
  ),
  // 3D came to the web in 2.3.
  (
    'installation',
    '- **3D** scenes and models load but are not drawn, and 3D physics does '
        'not run.',
    '- **3D** draws with WebGL 2, and 3D physics runs on Jolt as '
        'WebAssembly. Neither needs a switch.',
  ),
  (
    'editor',
    'made for `just_game_engine` 2.0.0, with Flutter 3.47 (3.47.1 or newer;',
    'made for `just_game_engine` 2.3.0, with Flutter 3.47 to 3.50 (3.47.1 or '
        'newer;',
  ),
  (
    'editor',
    '(debugging.md#recording-frames)',
    '(/docs/debugging#recording-frames)',
  ),
  (
    'graphics-3d',
    'The engine is made for Flutter 3.47 (3.47.1 or newer;',
    'The engine is made for Flutter 3.47 to 3.50 (3.47.1 or newer;',
  ),
];

void main(List<String> args) {
  try {
    _sync(args);
  } on _SyncError catch (e) {
    stderr.writeln('sync_docs: ${e.message}');
    exitCode = 1;
  }
}

void _sync(List<String> args) {
  if (!File(_siteFile).existsSync()) {
    throw _SyncError("Run this in the site's root folder (no $_siteFile).");
  }
  final siteVersion = _siteEngineVersion();
  final site = (_option(args, '--site') ?? _defaultSite).replaceAll(
    RegExp(r'/+$'),
    '',
  );

  final source = _option(args, '--from') ?? _pubCachePackage(siteVersion);
  final guides = _guidesDir(source);
  final pubspec = File('${guides.parent.parent.path}/pubspec.yaml');
  var version = siteVersion;
  var description = '';
  if (pubspec.existsSync()) {
    final yaml = pubspec.readAsStringSync();
    version = _field(yaml, 'version') ?? siteVersion;
    description = _field(yaml, 'description') ?? '';
    if (version != siteVersion) {
      throw _SyncError(
        'The guides are for just_game_engine $version, but Versions.engine '
        'is $siteVersion. Update $_siteFile first.',
      );
    }
  }

  final sections = _readIndex(
    File('${guides.path}/README.md').readAsStringSync(),
  );
  final edits = [..._siteEdits];
  final pages = <_Guide>[];
  for (final section in sections) {
    for (final entry in section.entries) {
      var text = _readGuide(guides, entry.slug);
      for (final edit in [...edits]) {
        if (edit.$1 != entry.slug) continue;
        final count = edit.$2.allMatches(text).length;
        if (count != 1) {
          throw _SyncError(
            'The site edit to ${entry.slug}.md expects "${edit.$2}" once, '
            'and found it $count times. Update _siteEdits in this tool.',
          );
        }
        text = text.replaceFirst(edit.$2, edit.$3);
        edits.remove(edit);
      }
      pages.add(_Guide.parse(entry, section.name, text));
    }
  }
  for (final edit in edits) {
    throw _SyncError('A site edit names ${edit.$1}, which is not a guide.');
  }

  _writeMarkdown(pages);
  _writeLlms(pages, sections, site, version, description);
  _writePages(pages, version);
  stdout.writeln(
    'Synced ${pages.length} guides from just_game_engine $version '
    '(${guides.path}).',
  );
}

/// The `engine` version in [_siteFile].
String _siteEngineVersion() {
  final m = RegExp(
    r"static const engine = '([^']+)'",
  ).firstMatch(File(_siteFile).readAsStringSync());
  if (m == null) throw _SyncError('No Versions.engine in $_siteFile.');
  return m.group(1)!;
}

/// The just_game_engine package of [version] in the pub cache.
String _pubCachePackage(String version) {
  final env = Platform.environment;
  final cache =
      env['PUB_CACHE'] ??
      (Platform.isWindows
          ? '${env['LOCALAPPDATA']}\\Pub\\Cache'
          : '${env['HOME']}/.pub-cache');
  final dir = '$cache/hosted/pub.dev/just_game_engine-$version';
  if (!Directory(dir).existsSync()) {
    throw _SyncError(
      'just_game_engine $version is not in the pub cache ($dir). Fetch it '
      'with `dart pub cache add just_game_engine --version $version`, or '
      'pass --from.',
    );
  }
  return dir;
}

/// [path]'s doc/guides folder, or [path] itself when it is one.
Directory _guidesDir(String path) {
  for (final dir in [Directory('$path/doc/guides'), Directory(path)]) {
    if (File('${dir.path}/README.md').existsSync() &&
        dir.listSync().whereType<File>().length > 1) {
      return Directory(dir.absolute.path);
    }
  }
  throw _SyncError('No doc/guides/README.md in $path.');
}

/// A guide's text: the package's, or the last synced copy if it ships none.
String _readGuide(Directory guides, String slug) {
  final file = File('${guides.path}/$slug.md');
  if (file.existsSync()) return _normalize(file.readAsStringSync());
  final kept = File('$_webDocs/$slug.md');
  if (kept.existsSync()) {
    stderr.writeln(
      'Warning: the package lists $slug.md but does not ship it; kept the '
      "site's copy ($_webDocs/$slug.md).",
    );
    return _normalize(kept.readAsStringSync());
  }
  throw _SyncError(
    'The package lists $slug.md but does not ship it, and $_webDocs has no '
    'copy. Put the guide there (from the engine repository) and run again.',
  );
}

String _normalize(String text) {
  final lf = text.replaceAll('\r\n', '\n');
  return lf.endsWith('\n') ? lf : '$lf\n';
}

void _writeMarkdown(List<_Guide> pages) {
  final dir = Directory(_webDocs)..createSync(recursive: true);
  final slugs = {for (final p in pages) '${p.slug}.md'};
  for (final file in dir.listSync().whereType<File>()) {
    final name = file.uri.pathSegments.last;
    if (name.endsWith('.md') && !slugs.contains(name)) file.deleteSync();
  }
  for (final page in pages) {
    File('${dir.path}/${page.slug}.md').writeAsStringSync(page.text);
  }
}

/// llms.txt and llms-full.txt, in the format of the engine's
/// tool/llms_txt.dart.
void _writeLlms(
  List<_Guide> pages,
  List<_Section> sections,
  String site,
  String version,
  String description,
) {
  final bySlug = {for (final p in pages) p.slug: p};
  final index = StringBuffer()
    ..writeln('# Just Game Engine')
    ..writeln()
    ..writeln('> $description')
    ..writeln()
    ..writeln(
      'These guides are for just_game_engine $version (pub.dev). A game '
      'depends on `just_game_engine`; its level editor is '
      '`just_game_engine_editor` (a dev dependency, never shipped), and the '
      '`just` CLI (`just_core_cli` with `just_game_engine_cli`) creates, '
      'runs, checks and upgrades games. In a game, `just game mcp` serves '
      'these guides and the API of the exact versions the game resolved to '
      'an AI assistant over MCP.',
    );
  final full = StringBuffer()
    ..writeln('# Just Game Engine $version: the guides')
    ..writeln()
    ..writeln('> $description');
  for (final section in sections) {
    index
      ..writeln()
      ..writeln('## ${section.name}')
      ..writeln();
    for (final entry in section.entries) {
      final page = bySlug[entry.slug]!;
      index.writeln(
        '- [${page.title}]($site/docs/${page.slug}.md): ${page.summary}',
      );
      full
        ..writeln()
        ..writeln('---')
        ..writeln()
        ..writeln('<!-- $site/docs/${page.slug} -->')
        ..writeln()
        ..write(page.text);
    }
  }
  index
    ..writeln()
    ..writeln('## Optional')
    ..writeln()
    ..writeln(
      '- [API reference](https://pub.dev/documentation/just_game_engine/'
      'latest/): every public class and member, from the doc comments',
    )
    ..writeln(
      '- [Examples](https://examples.engine.justunknown.com/): the engine '
      'feature by feature, running',
    );
  File('web/llms.txt').writeAsStringSync(index.toString());
  File('web/llms-full.txt').writeAsStringSync(full.toString());
}

void _writePages(List<_Guide> pages, String version) {
  final out = StringBuffer()
    ..writeln('// GENERATED by tool/sync_docs.dart from the guides of')
    ..writeln('// just_game_engine $version. Do not edit: run the tool again.')
    ..writeln()
    ..writeln("import 'doc_models.dart';")
    ..writeln()
    ..writeln('/// The engine version the pages were synced from.')
    ..writeln("const docsEngineVersion = '$version';")
    ..writeln()
    ..writeln('/// Every docs page, in sidebar order.')
    ..writeln('const List<DocPage> docPages = [');
  for (final page in pages) {
    out
      ..writeln('  DocPage(')
      ..writeln('    id: ${_dartString(page.slug)},')
      ..writeln('    title: ${_dartString(page.title)},')
      ..writeln('    group: ${_dartString(page.group)},')
      ..writeln('    summary:')
      ..writeln('        ${_dartString(page.summary)},')
      ..writeln('    body: ${_dartBlock(page.body)},')
      ..writeln('  ),');
  }
  out.writeln('];');
  File(_pagesFile).writeAsStringSync(out.toString());
}

/// A one-line Dart string literal.
String _dartString(String s) {
  if (!s.contains("'") && !s.contains(r'\') && !s.contains(r'$')) {
    return "'$s'";
  }
  if (!s.contains('"') && !s.contains(r'\') && !s.contains(r'$')) {
    return '"$s"';
  }
  return "'${_escape(s)}'";
}

/// A multi-line Dart string literal, raw where it can be.
String _dartBlock(String s) {
  if (!s.contains("'''") && !s.endsWith("'")) return "r'''\n$s'''";
  if (!s.contains('"""') && !s.endsWith('"')) return 'r"""\n$s"""';
  return "'''\n${_escape(s)}'''";
}

String _escape(String s) =>
    s.replaceAll(r'\', r'\\').replaceAll(r'$', r'\$').replaceAll("'", r"\'");

/// One guide: `# Title`, then `_Section_ · Summary`, then the body.
class _Guide {
  _Guide(this.slug, this.title, this.group, this.summary, this.body, this.text);

  factory _Guide.parse(_Entry entry, String section, String text) {
    final lines = text.split('\n');
    final title = RegExp(r'^# (.+)$').firstMatch(lines.first)?.group(1);
    final lede = lines
        .skip(1)
        .firstWhere((l) => l.trim().isNotEmpty, orElse: () => '');
    final m = RegExp(r'^_(.+?)_ · (.+)$').firstMatch(lede.trim());
    if (title == null || m == null) {
      throw _SyncError(
        '${entry.slug}.md does not start with "# Title" and '
        '"_Section_ · Summary".',
      );
    }
    if (m.group(1) != section) {
      throw _SyncError(
        '${entry.slug}.md says it is in "${m.group(1)}", but the index lists '
        'it under "$section".',
      );
    }
    final start = lines.indexOf(lede) + 1;
    final body = lines.skip(start).join('\n').replaceFirst(RegExp(r'^\n+'), '');
    return _Guide(entry.slug, title.trim(), section, m.group(2)!, body, text);
  }

  final String slug;
  final String title;
  final String group;
  final String summary;
  final String body;

  /// The whole guide, as served at `/docs/<slug>.md`.
  final String text;
}

class _Section {
  _Section(this.name);

  final String name;
  final List<_Entry> entries = [];
}

class _Entry {
  _Entry(this.slug);

  final String slug;
}

/// The sections of doc/guides/README.md (`## Section`) and their guides
/// (`- [Title](slug.md): summary`), in order.
List<_Section> _readIndex(String readme) {
  final sections = <_Section>[];
  final entry = RegExp(r'^- \[(.+?)\]\(([\w-]+)\.md\):\s*(.*)$');
  for (final line in readme.split('\n').map((l) => l.trimRight())) {
    if (line.startsWith('## ')) {
      sections.add(_Section(line.substring(3).trim()));
    } else if (entry.firstMatch(line) case final m? when sections.isNotEmpty) {
      sections.last.entries.add(_Entry(m[2]!));
    }
  }
  if (sections.every((s) => s.entries.isEmpty)) {
    throw _SyncError('doc/guides/README.md lists no guides.');
  }
  return sections;
}

String? _option(List<String> args, String name) {
  final i = args.indexOf(name);
  return i >= 0 && i + 1 < args.length ? args[i + 1] : null;
}

/// A top-level `key: value` of a pubspec, unquoted.
String? _field(String yaml, String key) {
  final m = RegExp('^$key:\\s*(.+)\$', multiLine: true).firstMatch(yaml);
  final v = m?.group(1)?.trim();
  if (v == null) return null;
  return v.length > 1 && (v.startsWith('"') || v.startsWith("'"))
      ? v.substring(1, v.length - 1)
      : v;
}

class _SyncError implements Exception {
  _SyncError(this.message);

  final String message;
}
