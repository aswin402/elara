<a id="readme-top"></a>

<!-- PROJECT SHIELDS -->
<div align="center">

[![Version][version-shield]][changelog-url]
[![Contributors][contributors-shield]][contributors-url]
[![Forks][forks-shield]][forks-url]
[![Stargazers][stars-shield]][stars-url]
[![Issues][issues-shield]][issues-url]
[![MIT License][license-shield]][license-url]

</div>

<!-- PROJECT LOGO -->
<br />
<div align="center">
  <a href="https://github.com/aswin402/elara">
    <img src="assets/icons/elara_icon.png" alt="ELARA Logo" width="88" height="88">
  </a>

  <h3 align="center">ELARA</h3>

  <p align="center">
    <strong>A little better every day.</strong>
    <br />
    A calm, editorial, offline-first English vocabulary learning application built with Flutter, Drift (SQLite), Riverpod, and Supabase.
    <br />
    <a href="https://github.com/aswin402/elara/blob/main/docs/ARCHITECTURE.md"><strong>Explore the docs »</strong></a>
    <br />
    <br />
    <a href="https://github.com/aswin402/elara/blob/main/CHANGELOG.md">Changelog</a>
    &middot;
    <a href="https://github.com/aswin402/elara/issues/new?labels=bug">Report Bug</a>
    &middot;
    <a href="https://github.com/aswin402/elara/issues/new?labels=enhancement">Request Feature</a>
  </p>
</div>

<!-- TABLE OF CONTENTS -->
<details>
  <summary>Table of Contents</summary>
  <ol>
    <li>
      <a href="#about-the-project">About The Project</a>
      <ul>
        <li><a href="#key-highlights">Key Highlights</a></li>
        <li><a href="#architecture">Architecture</a></li>
        <li><a href="#built-with">Built With</a></li>
      </ul>
    </li>
    <li>
      <a href="#getting-started">Getting Started</a>
      <ul>
        <li><a href="#prerequisites">Prerequisites</a></li>
        <li><a href="#installation">Installation</a></li>
        <li><a href="#optional-supabase-content-sync">Optional Supabase Content Sync</a></li>
      </ul>
    </li>
    <li><a href="#usage">Usage</a></li>
    <li><a href="#roadmap">Roadmap</a></li>
    <li><a href="#contributing">Contributing</a></li>
    <li><a href="#license">License</a></li>
    <li><a href="#contact">Contact</a></li>
    <li><a href="#acknowledgments">Acknowledgments</a></li>
  </ol>
</details>

<!-- ABOUT THE PROJECT -->
## About The Project

<div align="center">
  <img src="docs/images/home_light.png" alt="ELARA Light Mode Home Screen" width="280" />
  &nbsp;&nbsp;&nbsp;&nbsp;
  <img src="docs/images/home_dark.png" alt="ELARA Dark Mode Home Screen" width="280" />
</div>

<br />

Most vocabulary apps feel noisy, gamified, and dependent on constant connectivity. **ELARA** is crafted like a quiet editorial reading room—designed to help you open the app, genuinely understand 3 to 10 meaningful English words in real-world context, reinforce them with spaced repetition, and close the app within five minutes.

### Key Highlights

- **Organic Minimalist Editorial UI**: Inspired by fine-paper gallery typography—tonal surface layering (no harsh 1px boxes), bold serif hero words (`NotoSerif`), crisp IPA phonetics (`NotoSansIPA`), book-highlighter accents, frosted-glass floating navigation, and harmonized Light & Dark themes.
- **True Offline-First Experience**: Ships with a bundled 60-word, 12-category editorial catalog stored in local SQLite via Drift (native SQLite on Android/iOS/Desktop and Wasm SQLite + VFS fallback on Web). Works from first launch with **zero account required**.
- **Contextual Deep Learning**: Every word includes IPA transcription, spoken pronunciation guide / audio playback, numbered primary and nuanced meanings, usage quotes with automatic target-word highlighting, common phrases, synonyms, and antonyms.
- **Spaced Repetition & 6 Offline Quiz Modes**: Configurable SM-2-inspired review queues (*Due*, *Forgotten*, *Difficult*, *Learned*) plus 6 locally generated quizzes (*Meaning*, *Synonym*, *Antonym*, *Fill in the Blank*, *Correct Usage*, and interactive *Match Words & Meanings*).
- **Timezone-Safe Streaks & Incremental Sync**: Local calendar-date streaks resist offline periods and timezone shifts. Optional read-only Supabase synchronization updates vocabulary incrementally in atomic SQLite transactions without ever disturbing bookmarks or user progress.

### Architecture

```text
Flutter Presentation (Material 3 Editorial Design System + GoRouter)
         │
     Riverpod (Dependency Injection & Reactive Providers)
         │
  Feature Repositories (Vocabulary · Learning · Revision · Quiz · Bookmarks · Progress · Settings)
         │
         ├── Local Source (Primary): Drift + SQLite (bundled offline seed + v1→v2 migrations)
         └── Remote Source (Optional): Supabase PostgREST via Dio (incremental versioned sync)
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

### Built With

* [![Flutter][Flutter-shield]][Flutter-url]
* [![Dart][Dart-shield]][Dart-url]
* [![Riverpod][Riverpod-shield]][Riverpod-url]
* [![SQLite][SQLite-shield]][SQLite-url]
* [![Supabase][Supabase-shield]][Supabase-url]
* [![PostgreSQL][PostgreSQL-shield]][PostgreSQL-url]

Core packages: `flutter_riverpod`, `go_router`, `drift`, `sqlite3`, `dio`, `freezed`, `json_serializable`, `shared_preferences`, `connectivity_plus`, `flutter_local_notifications`, `just_audio`, and bundled SIL OFL fonts (`NotoSerif`, `Lato`, `NotoSansIPA`).

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- GETTING STARTED -->
## Getting Started

Follow these steps to run ELARA locally on Android, iOS, Linux, or Web.

### Prerequisites

* Flutter SDK `3.27+` (tested on Flutter `3.47.6` / Dart `3.13.5`)
* Android Studio / Android SDK (for Android builds) or Xcode (for iOS builds)
* Optional: [Supabase CLI](https://supabase.com/docs/guides/cli) if hosting remote vocabulary updates

### Installation

1. Clone the repository
   ```sh
   git clone https://github.com/aswin402/elara.git
   cd elara
   ```
2. Install Dart and Flutter dependencies
   ```sh
   flutter pub get
   ```
3. Generate Drift database and Freezed model files
   ```sh
   dart run build_runner build
   ```
4. Verify static analysis and tests
   ```sh
   flutter analyze
   flutter test
   ```
5. Launch the app (works completely offline out of the box)
   ```sh
   flutter run
   ```

### Optional Supabase Content Sync

To enable remote incremental vocabulary updates without shipping app updates:

1. Apply the PostgreSQL schema and Row Level Security policies in [`supabase/migrations/20261216000001_initial_schema.sql`](supabase/migrations/20261216000001_initial_schema.sql) and optional seed data in [`supabase/seed.sql`](supabase/seed.sql).
2. Pass **only** your project URL and public anon key via `--dart-define` (never embed a `service_role` key):
   ```sh
   flutter run \
     --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
     --dart-define=SUPABASE_ANON_KEY=YOUR_PUBLIC_ANON_KEY
   ```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- USAGE -->
## Usage

- **Home**: Opens directly onto today's featured word exhibit with meanings, highlighted usage quotes, an atmospheric visual context card to launch your full daily session, synonyms/antonyms, quick bookmarking, and instant Light/Dark theme toggling.
- **Explore**: Search words or definitions offline, browse all 12 curated collections, filter by proficiency level (`Beginner`, `Intermediate`, `Advanced`), or jump alphabetically (`A–Z`).
- **Revision**: Review words scheduled by spaced repetition (*Due*, *Forgotten*, *Difficult*, *Learned*) and practice across all 6 offline quiz formats.
- **Profile & Settings**: View streaks, quiz accuracy, 14-day consistency, weekly activity, manage bookmarks, adjust daily goals/interests, schedule local daily reminders, and trigger manual vocabulary sync.

### Release Build (Android)

```sh
flutter build apk --release
```

### Further Documentation

- [Architecture & ADRs](docs/ARCHITECTURE.md)
- [Admin Content Management System Plan](docs/ADMIN_CMS.md)
- [Privacy Policy](docs/PRIVACY_POLICY.md)
- [Changelog](CHANGELOG.md)

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- ROADMAP -->
## Roadmap

- [x] **v0.0.1 — Foundation & Core Offline Experience**
  - [x] Feature-first Clean Architecture with Riverpod, GoRouter, and Drift (SQLite + Wasm Web support)
  - [x] Bundled 60-word / 12-category offline vocabulary catalog + v1 → v2 schema migration
  - [x] Organic Minimalist editorial design system (Light & Dark themes, bundled SIL OFL fonts)
  - [x] Onboarding, Home exhibit, Daily Vocabulary flow, Word Explorer, Search, and Bookmarks
  - [x] Spaced repetition revision engine, all 6 offline quiz types, Progress tracking, and timezone-safe streaks
  - [x] Supabase PostgreSQL schema, read-only RLS policies, and incremental transactional sync engine
  - [x] Local daily reminders, custom Android/iOS icons & splash screens, 26 automated tests, Android release APK
- [x] **v0.0.2 — Engineering Hardening & Algorithm Refinement**
  - [x] Hardened Supabase RLS (`bump_content_version` lockdown, publication tombstones, child-table `updated_at` triggers)
  - [x] Paginated server-watermarked incremental sync, local timezone notifications + Android receivers, and chunked SQLite queries
  - [x] Unified morphological `WordTextMatcher` (zero regex hacks), leak-free quizzes, DST-safe start-of-day SRS & streak anchoring
  - [x] Lifecycle-safe screens, Drift table-scoped invalidation, theme-aware artwork tokens, and 44 automated tests
- [x] **v0.0.3 — Customization Studio & Streamlined UI**
  - [x] Dedicated Settings page (accessible from Home top bar) with live Theme/Palette, Card, Corner, Typography, Quote Highlight, Nav Bar, and 6 Home Visual Card artwork variants
  - [x] Streamlined 3-tab navigation (Home, Explore, Profile), focused stats-only Profile, and Saved Bookmarks in Settings
  - [x] Full-width responsive `AtmosphericMoodCard`, tightened bottom spacing, sleek floating Bookmark pill, and 46 passing tests
- [x] **v0.0.4 — Luxury Font Suite, Icon Packs & Micro-Motion**
  - [x] 8 bundled offline SIL OFL font pairings (`Editorial`, `Apple Minimal` / Inter, `Luxury Couture` / Cormorant, `Maison Serif` / Playfair, `Classic Book` / Newsreader, `Modern Luxury` / Plus Jakarta Sans, `Minimal Swiss` / DM Sans, and `OpenMono`)
  - [x] 4 customizable icon packs (`HugeIcons`, `Lucide`, `Fine Line`, `Classic`) and 4 micro-animation styles (`Morph`, `Lively`, `Subtle`, `Still`) wired app-wide via `ElaraIcon`
  - [x] Compact icon-only floating bookmark button on Home and live specimen/motion previews in Settings
- [x] **v0.0.5 — Theme-Adaptive SVG Visual Plates**
  - [x] Converted all 5 Home visual context artworks into bundled offline `.svg` plates (`assets/illustrations/`)
  - [x] Added `ElaraMoodSvgColorMapper` so every SVG dynamically recolors to match the active Light/Dark theme and Color Palette
- [ ] **v0.1.0 — Admin CMS & Expanded Vocabulary Packs**
  - [ ] Web-based editorial Admin CMS with CSV/JSON dry-run validation and approval workflow
  - [ ] Bundled studio pronunciation audio clips for core words
- [ ] **v0.2.0 — Store Release & Cloud Backup (Optional)**
  - [ ] Google Play Store & Apple App Store submission
  - [ ] Optional encrypted user progress backup

See the [open issues](https://github.com/aswin402/elara/issues) for proposed features and known issues.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- CONTRIBUTING -->
## Contributing

Contributions make the open-source community a great place to learn, inspire, and create. Any contributions you make are **greatly appreciated**.

1. Fork the Project
2. Create your Feature Branch (`git checkout -b feature/amazing-improvement`)
3. Commit your Changes (`git commit -m 'Add amazing improvement'`)
4. Push to the Branch (`git push origin feature/amazing-improvement`)
5. Open a Pull Request

Please ensure `flutter analyze` reports zero issues and `flutter test` passes before opening a PR.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- LICENSE -->
## License

Distributed under the MIT License. See [`LICENSE`](LICENSE) for more information.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- CONTACT -->
## Contact

Aswin — [@aswin402](https://github.com/aswin402) — aswinvishal402@gmail.com

Project Link: [https://github.com/aswin402/elara](https://github.com/aswin402/elara)

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- ACKNOWLEDGMENTS -->
## Acknowledgments

* [Best-README-Template](https://github.com/othneildrew/Best-README-Template) for README structure inspiration
* [Google Fonts — Noto Serif, Noto Sans & Lato](https://fonts.google.com/) (SIL Open Font License)
* [Drift](https://drift.simonbinder.eu/) for type-safe offline SQLite across native and WebAssembly
* [Riverpod](https://riverpod.dev/) and [GoRouter](https://pub.dev/packages/go_router)
* [Supabase](https://supabase.com/) for PostgreSQL Row Level Security and versioned content delivery

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- MARKDOWN LINKS & IMAGES -->
[version-shield]: https://img.shields.io/badge/version-0.0.5-466370?style=for-the-badge
[changelog-url]: https://github.com/aswin402/elara/blob/main/CHANGELOG.md
[contributors-shield]: https://img.shields.io/github/contributors/aswin402/elara.svg?style=for-the-badge
[contributors-url]: https://github.com/aswin402/elara/graphs/contributors
[forks-shield]: https://img.shields.io/github/forks/aswin402/elara.svg?style=for-the-badge
[forks-url]: https://github.com/aswin402/elara/network/members
[stars-shield]: https://img.shields.io/github/stars/aswin402/elara.svg?style=for-the-badge
[stars-url]: https://github.com/aswin402/elara/stargazers
[issues-shield]: https://img.shields.io/github/issues/aswin402/elara.svg?style=for-the-badge
[issues-url]: https://github.com/aswin402/elara/issues
[license-shield]: https://img.shields.io/github/license/aswin402/elara.svg?style=for-the-badge
[license-url]: https://github.com/aswin402/elara/blob/main/LICENSE
[Flutter-shield]: https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white
[Flutter-url]: https://flutter.dev/
[Dart-shield]: https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white
[Dart-url]: https://dart.dev/
[Riverpod-shield]: https://img.shields.io/badge/Riverpod-2D3432?style=for-the-badge&logo=dart&logoColor=C9E7F7
[Riverpod-url]: https://riverpod.dev/
[SQLite-shield]: https://img.shields.io/badge/SQLite_%2B_Drift-003B57?style=for-the-badge&logo=sqlite&logoColor=white
[SQLite-url]: https://drift.simonbinder.eu/
[Supabase-shield]: https://img.shields.io/badge/Supabase-3ECF8E?style=for-the-badge&logo=supabase&logoColor=white
[Supabase-url]: https://supabase.com/
[PostgreSQL-shield]: https://img.shields.io/badge/PostgreSQL-4169E1?style=for-the-badge&logo=postgresql&logoColor=white
[PostgreSQL-url]: https://www.postgresql.org/
