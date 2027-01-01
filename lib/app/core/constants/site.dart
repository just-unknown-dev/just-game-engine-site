/// Versions shown across the site. Update these when a package is released,
/// and run `dart run tool/sync_docs.dart` for a new engine version.
abstract final class Versions {
  /// The engine release the site and its docs are written for.
  static const engine = '2.3.0';

  /// The last 1.x release, for games not yet migrated.
  static const engineLegacy = '1.6.1';

  /// The editor's stage, as it shows on its own start card.
  static const editor = '0.2.2';
  static const editorStage = 'Beta';

  static const gameCli = '0.3.2';
  static const coreCli = '0.3.0';

  /// The tool set (`just` and its plugins, from just_core_cli) and the game
  /// set (the engine's packages, from just_game_engine_cli) that `just`
  /// installs and upgrades to. They move on their own.
  static const toolSet = '2026.11.2';
  static const gameSet = '2026.12';

  /// The oldest Flutter the engine supports, and the series it is made for:
  /// each engine release is made for the Flutter versions it is tested on,
  /// since 3D draws with Flutter GPU.
  static const flutter = '3.47.1';
  static const flutterSeries = '3.47 to 3.50';

  /// The exact Flutter the `just` CLI pins a new game to (and tested on).
  static const flutterPinned = '3.50.4';

  /// The range a game's pubspec holds Flutter to.
  static const flutterRange = '>=3.47.1 <3.51.0';

  static const engineConstraint = '^$engine';
  static const editorConstraint = '^$editor';
}

/// Every external link in one place.
abstract final class Links {
  /// This site.
  static const site = 'https://engine.justunknown.com';

  /// The docs for AI tools, written by `tool/sync_docs.dart` into `web/`.
  /// A full URL, so it opens the file rather than a route of the app.
  static const llms = '$site/llms.txt';

  static const org = 'https://github.com/just-unknown-dev';

  static const engineRepo = '$org/just-game-engine';
  static const editorRepo = '$org/just-game-engine-editor';
  static const gameCliRepo = '$org/just-game-engine-cli';
  static const coreCliRepo = '$org/just-core-cli';

  /// The project templates (the Templates page).
  static const platformer2dTemplateRepo = '$org/just-2d-platformer-template';
  static const platformer3dTemplateRepo = '$org/just-3d-platformer-template';
  static const thirdPersonTemplateRepo = '$org/just-third-person-template';
  static const firstPersonTemplateRepo = '$org/just-first-person-template';
  static const racing2dTemplateRepo = '$org/just-2d-racing-template';
  static const racing3dTemplateRepo = '$org/just-3d-racing-template';

  /// On pub.dev, where it is always the released version's.
  static const engineChangelog =
      'https://pub.dev/packages/just_game_engine/changelog';
  static const engineMigration = '$engineRepo/blob/main/MIGRATION.md';
  static const engineIssues = '$engineRepo/issues';

  static const enginePub = 'https://pub.dev/packages/just_game_engine';
  static const editorPub = 'https://pub.dev/packages/just_game_engine_editor';
  static const gameCliPub = 'https://pub.dev/packages/just_game_engine_cli';
  static const coreCliPub = 'https://pub.dev/packages/just_core_cli';
  static const publisher =
      'https://pub.dev/publishers/justunknown.com/packages';

  static const apiReference =
      'https://pub.dev/documentation/just_game_engine/latest/';

  /// The live examples, feature by feature, written for 2.0.
  static const examples = 'https://examples.engine.justunknown.com/';

  /// The community forum: GitHub Discussions on the engine repository.
  static const forum = '$engineRepo/discussions';

  static const discord = 'https://discord.gg/NtexTJ9S77';

  /// The engine's YouTube channel (the release trailer).
  static const youtube = 'https://www.youtube.com/@JustGameEngine';
  static const company = 'https://justunknown.com';
}
