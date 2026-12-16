# Changelog

All notable changes to **ELARA** will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.0.1] - 2026-12-16

Initial offline-first release of **ELARA** (*"A little better every day."*).

### Added

#### Core Architecture & Offline Database
- Feature-first Clean Architecture (`lib/app`, `lib/core`, `lib/features`, `lib/shared`) powered by Riverpod, GoRouter, Freezed, and JSON Serializable.
- Local-first Drift + SQLite database (`AppDatabase`) with 12 normalized tables (`categories`, `words`, `synonyms`, `antonyms`, `examples`, `phrases`, `daily_lessons`, `user_progress`, `bookmarks`, `quiz_results`, `daily_activity`, `app_metadata`), explicit foreign-key constraints, indexes, and tested schema v1 → v2 migration.
- Cross-platform SQLite connection layer supporting native SQLite on Android/iOS/Desktop and bundled WebAssembly (`web/sqlite3.wasm`) + IndexedDB/InMemory fallback on Flutter Web.
- Bundled offline vocabulary catalog (`assets/data/seed_vocabulary.json`) with 60 curated English words across all 12 categories (`Everyday English`, `Communication`, `Personality`, `Emotions`, `Professional English`, `Academic English`, `Business English`, `Relationships`, `Thinking and Ideas`, `Advanced Vocabulary`, `Common Expressions`, `Descriptive Words`), seeded transactionally on first launch.

#### Learning Experience & Features
- **Onboarding**: Account-free 4-step setup capturing English proficiency level, daily word goal (3, 5, or 10), and primary learning goal with a Skip option and local persistence.
- **Home Gallery**: Editorial word-of-the-day exhibit opening directly onto today's featured word with IPA phonetics, spoken pronunciation cue/audio playback, numbered `01.` / `02.` meanings, highlighted italic serif usage quotes, an offline monochrome misty-valley visual context plate, synonyms & antonyms, curator usage note, quick bookmark FAB, and instant Light/Dark theme toggle.
- **Daily Vocabulary Reader**: Full-screen distraction-free paged reading flow with progress bar, bookmarking, audio/spoken pronunciation support, mark-as-learned scheduling, and session completion summary.
- **Word Explorer & Bookmarks**: Offline SQLite search by word or definition, 12 curated collection filters, difficulty filters, A–Z alphabetical index, paginated lazy loading, full word detail screen, offline searchable bookmarks, and dedicated bookmarked-word review mode.
- **Spaced Repetition Revision**: Configurable SM-2-inspired `SpacedRepetitionEngine` powering *Due*, *Forgotten*, *Difficult*, and *Learned* review queues with 4-tier confidence ratings (`Forgot`, `Hard`, `Good`, `Easy`).
- **Offline Quizzes**: All 6 locally generated quiz formats (*Choose the Meaning*, *Choose the Synonym*, *Choose the Antonym*, *Fill in the Blank*, *Identify Correct Usage*, and interactive *Match Words & Meanings*) with immediate explanations, accuracy tracking, and saved score history.
- **Progress & Timezone-Safe Streaks**: Profile analytics view tracking current/longest streaks, learned/mastered/reviewed counts, quiz accuracy, 14-day consistency, and 7-day learning activity using DST- and timezone-safe calendar date keys.
- **Settings & Notifications**: Daily word goal, English proficiency, multi-select learning interests, Light/Dark/System theme selector, opt-in local daily reminder scheduling (`flutter_local_notifications` + `timezone`), manual vocabulary synchronization, About ELARA, Privacy Policy, and version info.

#### Organic Minimalist Design System
- Custom Material 3 "Lexical Curator" design system following the tonal "No-Line" architecture (`#F9F9F7` / `#F2F4F2` / `#ECEFEC` / `#FFFFFF` light; `#141615` / `#1B1E1D` / `#222624` / `#262A28` dark) with slate-blue book-highlighter accents (`#466370` / `#C9E7F7`), ambient shadows, silk-gradient pill CTAs, and frosted-glass floating bottom navigation.
- Bundled SIL Open Font License typography (`NotoSerif`, `NotoSerifDisplay`, `Lato`, `NotoSansIPA`) for offline-ready editorial rendering and crisp IPA symbols.

#### Backend, Sync & Release Prep
- Supabase PostgreSQL migration (`supabase/migrations/20261216000001_initial_schema.sql`) with strict read-only Row Level Security for client apps, approval-gated publishing constraint (`chk_published_requires_approval`), version bump RPC, and aligned `supabase/seed.sql`.
- Dio-based Supabase REST client and transactional incremental `SyncService` / `ContentSyncApplier` with retry backoff, payload validation, duplicate prevention, soft deletion, and full preservation of user bookmarks and progress.
- Generated bespoke ELARA serif `E` app icons across Android (`mipmap-*`) and iOS (`AppIcon.appiconset`), light/dark launch splash screens, Android predictive back & desugaring configuration, WebKit2GTK WebAudio boot shim, and project documentation (`docs/ARCHITECTURE.md`, `docs/ADMIN_CMS.md`, `docs/PRIVACY_POLICY.md`).

### Verified
- `flutter analyze`: 0 issues.
- `flutter test`: 26 automated unit, database, v1 → v2 migration, timezone/streak, sync, and end-to-end widget tests passing.
- `flutter build apk --release`: Verified Android release APK build.
- Live responsive overflow audit across 5 viewport presets (`mobile-small`, `iphone`, `mobile`, `tablet`, `desktop`): 0 DOM and 0 RenderFlex overflows.

[0.0.1]: https://github.com/aswin402/elara/releases/tag/v0.0.1

