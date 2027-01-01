# Just Game Engine Site

Official website for [Just Game Engine](https://github.com/just-unknown-dev/just-game-engine): a Flutter game engine, its [level editor](https://github.com/just-unknown-dev/just-game-engine-editor) and the [`just` CLI](https://github.com/just-unknown-dev/just-game-engine-cli).

**Live site:** [engine.justunknown.com](https://engine.justunknown.com)

## Features

- **Home** (`/`): Just Game Engine 2.3, the 2.0 release trailer (`SitePages.trailer`: the thumbnail is served by the site, and YouTube's player loads only when played), games made with the engine (`SitePages.games`: Dustline, Hover Courier and Outpost, in one container that loads a game in place only when played, one at a time; a phone opens it in its own tab), showcase screenshots, the toolkit, what's new, subsystems and getting started
- **Features** (`/features`): every engine area, filterable by category
- **Editor** (`/editor`): tour, features, setup and shortcuts for `just_game_engine_editor` 0.2.2
- **CLI** (`/cli`): the `just` commands (`just_game_engine_cli` 0.3.2), how they keep a project safe, flags and exit codes
- **Templates** (`/templates`): the six project templates, with pictures and how to start from each
- **Docs** (`/docs/<page>`): the engine's 37 guides for 2.3.0, with search and an "On this page" outline
- **Docs for AI tools**: `/llms.txt`, `/llms-full.txt` and each guide as Markdown at `/docs/<page>.md`
- **Roadmap** (`/roadmap`): shipped, in-progress and next work, built from the changelogs
- Light and dark themes; the choice is saved per visitor
- **Fast first load and SEO**: every page is real HTML (its own title, description, canonical URL, Open Graph and JSON-LD, and its content) that shows at once and gives way to Flutter on its first frame; plus `sitemap.xml`, `robots.txt` and a real 404

## Tech Stack

- Flutter Web
- Firebase Hosting
- Firebase Remote Config
- Auto Route (navigation)
- Google Fonts

## Getting Started

### Prerequisites

- Flutter with Dart 3.11 or newer (the site is built with Flutter 3.50.0)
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
dart run tool/build.dart
firebase deploy --only hosting
```

`tool/build.dart` runs `flutter build web` (WebAssembly, with JavaScript for
browsers without it; no service worker), then writes the static pages around
it and the hosting rules into `firebase.json`. `--stage flutter|static` runs
one step, `--no-wasm` skips WebAssembly, and `--base-url` builds for a
preview channel. Plain `flutter build web` still works, but its site has
one page with no content for crawlers. Don't edit `hosting` in
`firebase.json` by hand: change `EngineSite.hosting` in
`lib/site_builder/static_site.dart` (a test checks the two agree).

### How a page loads

The same idea as the Asset Store site, packaged as
[`just_web_shell`](packages/just_web_shell) (pure Dart, for other sites
too). This site keeps only its own pages, look and words in
`lib/site_builder/`.

1. **HTML first.** `/features` is `features.html`, `/docs/ecs` is
   `docs/ecs.html` (`cleanUrls` in `firebase.json`). Each is
   `web/index.html` with its slots filled by just_web_shell: the page's
   `<head>`, its CSS (inline, about 10 KB) and its content: the hero, the
   features, the roadmap, a whole guide with the docs sidebar. The words come
   from the same content the Flutter views draw
   (`lib/app/core/constants/site_pages.dart` and the data files), so they
   agree. Its fonts are Latin subsets, about 110 KB, cached for a year.
2. **Flutter starts behind it.** Firebase starts in the background, the
   fonts come from the site (`assets/fonts/`, the files google_fonts would
   fetch from Google, preloaded by `web/index.html` so they download
   alongside Flutter's code), and the first frame waits for them (up to
   3 s), so text doesn't change font in front of the visitor. On that frame
   Flutter's view fades in over the HTML, which then leaves the page.
3. **Moving around** happens in Flutter. `lib/app/core/seo/head_sync.dart`
   keeps the title, description, canonical URL and share tags right
   (just_web_shell's `applyHead`). A new page's content rises in under the
   nav bar (`lib/app/core/widgets/motion.dart`), and the mouse wheel glides
   rather than jumps (`smooth_scroll.dart`).

Unknown paths get `404.html` with a 404 status; old 1.x docs links get a
301 (`redirects` in `firebase.json`; a test checks every alias has one).

## Project Structure

```
packages/
└── just_web_shell/         # Fast first load and SEO for Flutter web (pure Dart, reusable)
lib/
├── main.dart
├── firebase_options.dart
├── site_builder/           # This site's static pages, structured data and hosting rules
│   └── fonts/              # Their fonts: WOFF2 subsets (tool/subset_fonts.py)
└── app/
    ├── core/
    │   ├── constants/      # Content, pure Dart: versions, links, page words, features, roadmap
    │   │   └── docs/       # Pages synced from the engine's guides, keywords, index, Markdown parser
    │   ├── seo/            # Keeps <head> right as Flutter changes page
    │   ├── services/       # Analytics, remote config
    │   ├── theme/          # Palettes (light/dark), text styles, theme cubit
    │   ├── utils/          # Responsive helpers, link opening
    │   └── widgets/        # Nav bar, footer, cards, code blocks, Markdown view
    ├── modules/
    │   ├── home/
    │   ├── features/
    │   ├── editor/
    │   ├── cli/
    │   ├── docs/
    │   ├── roadmap/
    │   ├── templates/
    │   └── not_found/
    └── routes/             # Auto Route configuration (run build_runner after edits)
```

## Updating content

- **Versions and links**: `lib/app/core/constants/site.dart`. Every page reads them from there.
- **Page titles, descriptions and heroes**: `site_pages.dart` in the same folder, with the navigation and footer links. The app and the static pages both read it. `lib/app/core/constants/` and `lib/site_builder/` stay pure Dart (no Flutter), because `tool/build.dart` runs them with `dart run`; a test checks.
- **Docs**: the pages are the engine's own guides (`doc/guides/` in the `just_game_engine` package), so edit them there. After a new engine release, set `Versions.engine` and run:
  ```bash
  dart pub cache add just_game_engine --version <version>   # if not cached yet
  dart run tool/sync_docs.dart
  ```
  It writes `lib/app/core/constants/docs/docs_pages.g.dart`, `web/docs/<page>.md`, `web/llms.txt` and `web/llms-full.txt` (`--from <folder>` reads a checkout instead). A guide the package lists but doesn't ship keeps its copy in `web/docs/`; the site's own edits to a guide are `_siteEdits` in the tool. Search keywords are in `docs_keywords.dart`. The tests check internal links, that every page renders, and that the docs match `Versions.engine`.
- **Features and roadmap**: `features_data.dart` and `roadmap_data.dart` in the same folder.
- **Screenshots**: `assets/screenshots/`, as WebP: the packages' 1920×1080 pictures resized to 1600×900, quality 82.
- **Fonts**: `assets/fonts/` holds the exact files google_fonts uses (with their OFL licences); after changing them, run `python tool/subset_fonts.py` (needs `pip install fonttools brotli`) for the static pages' subsets.
- **Share picture**: `web/og/default.png` (1200×630), made by `python tool/og_image.py` (needs Pillow).
- **Routes**: after changing `lib/app/routes/app_router.dart`, run `dart run build_runner build --delete-conflicting-outputs`.

## Links

- [Just Game Engine (pub.dev)](https://pub.dev/packages/just_game_engine)
- [GitHub](https://github.com/just-unknown-dev/just-game-engine)
- [Forum (GitHub Discussions)](https://github.com/just-unknown-dev/just-game-engine/discussions): the nav bar and footer link here
- [Discord](https://discord.gg/NtexTJ9S77)
- [justunknown.com](https://justunknown.com)