# Just Game Engine Site

Official website for [Just Game Engine](https://github.com/just-unknown-dev/just-game-engine): a Flutter game engine, its [level editor](https://github.com/just-unknown-dev/just-game-engine-editor) and the [`just` CLI](https://github.com/just-unknown-dev/just-game-engine-cli).

**Live site:** [engine.justunknown.com](https://engine.justunknown.com)

## Features

- **Home** (`/`): Just Game Engine 2.0, showcase screenshots, the toolkit, what's new, subsystems and getting started
- **Features** (`/features`): every engine area, filterable by category
- **Editor** (`/editor`): tour, features, setup and shortcuts for `just_game_engine_editor` 0.1
- **CLI** (`/cli`): the `just` commands (0.2), how they keep a project safe, flags and exit codes
- **Docs** (`/docs/<page>`): the engine's 30 guides for 2.0.0, with search and an "On this page" outline
- **Docs for AI tools**: `/llms.txt`, `/llms-full.txt` and each guide as Markdown at `/docs/<page>.md`
- **Roadmap** (`/roadmap`): shipped, in-progress and next work, built from the changelogs
- Light and dark themes; the choice is saved per visitor

## Tech Stack

- Flutter Web
- Firebase Hosting
- Firebase Remote Config
- Auto Route (navigation)
- Google Fonts

## Getting Started

### Prerequisites

- Flutter with Dart 3.11 or newer (the site is built with Flutter 3.47.9)
- Firebase CLI

### Setup

1. Clone the repository:
   ```bash
   git clone https://github.com/just-unknown-dev/just-game-engine-site.git
   cd just_game_engine_site
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Configure environment variables:
   ```bash
   cp .env.example .env
   ```
   Fill in your Firebase configuration values in `.env`.

4. Run the development server:
   ```bash
   flutter run -d chrome
   ```

## Deployment

Build and deploy to Firebase Hosting:

```bash
flutter build web --release
firebase deploy --only hosting
```

## Project Structure

```
lib/
├── main.dart
├── firebase_options.dart
└── app/
    ├── core/
    │   ├── constants/      # Site content: versions and links, features, roadmap
    │   │   └── docs/       # Pages synced from the engine's guides, keywords, index
    │   ├── services/       # Remote config
    │   ├── theme/          # Palettes (light/dark), text styles, theme cubit
    │   ├── utils/          # Responsive helpers, link opening
    │   └── widgets/        # Nav bar, footer, cards, code blocks, Markdown view
    ├── modules/
    │   ├── home/
    │   ├── features/
    │   ├── editor/
    │   ├── cli/
    │   ├── docs/
    │   └── roadmap/
    └── routes/             # Auto Route configuration (run build_runner after edits)
```

## Updating content

- **Versions and links**: `lib/app/core/constants/site.dart`. Every page reads them from there.
- **Docs**: the pages are the engine's own guides (`doc/guides/` in the `just_game_engine` package), so edit them there. After a new engine release, set `Versions.engine` and run:
  ```bash
  dart pub cache add just_game_engine --version <version>   # if not cached yet
  dart run tool/sync_docs.dart
  ```
  It writes `lib/app/core/constants/docs/docs_pages.g.dart`, `web/docs/<page>.md`, `web/llms.txt` and `web/llms-full.txt` (`--from <folder>` reads a checkout instead). A guide the package lists but doesn't ship keeps its copy in `web/docs/`; the site's own edits to a guide are `_siteEdits` in the tool. Search keywords are in `docs_keywords.dart`. The tests check internal links, that every page renders, and that the docs match `Versions.engine`.
- **Features and roadmap**: `features_data.dart` and `roadmap_data.dart` in the same folder.
- **Screenshots**: `assets/screenshots/`, as WebP: the packages' 1920×1080 PNGs resized to 1600×900, quality 82.
- **Routes**: after changing `lib/app/routes/app_router.dart`, run `dart run build_runner build --delete-conflicting-outputs`.

## Links

- [Just Game Engine (pub.dev)](https://pub.dev/packages/just_game_engine)
- [GitHub](https://github.com/just-unknown-dev/just-game-engine)
- [Forum (GitHub Discussions)](https://github.com/just-unknown-dev/just-game-engine/discussions): the nav bar and footer link here
- [Discord](https://discord.gg/NtexTJ9S77)
- [justunknown.com](https://justunknown.com)