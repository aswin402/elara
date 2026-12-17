# Changelog

All notable changes to **ELARA** will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.0.5] - 2026-12-17

Theme-adaptive bundled SVG illustrations for the Home visual context card and Settings previews.

### Added
- **5 Bundled Offline SVG Plates** (`assets/illustrations/`): Added standalone vector artwork files (`misty_valley.svg`, `coastal_horizon.svg`, `rolling_dunes.svg`, `botanical_mist.svg`, `geometric_zen.svg`) and promoted `flutter_svg: ^2.5.1` to a direct dependency.
- **Dynamic Theme Recoloring (`ElaraMoodSvgColorMapper`)**: Implemented a value-equatable `flutter_svg` `ColorMapper` that substitutes all SVG fills, strokes, and gradient stops onto the active Light/Dark theme's `ElaraMoodPalette`, `accent`, and `accentSoft` tokens while preserving opacity and SVG cache keys.

### Changed
- Replaced `CustomPainter` renderers in `AtmosphericMoodCard` and `VisualPlatePreview` with `SvgPicture.asset` powered by `ElaraMoodSvgColorMapper`.
- Enhanced `ElaraMoodPalette` harmony across all 5 Light and Dark color palettes (`Slate`, `Sage`, `Terracotta`, `Indigo`, `Monochrome`) so the SVG artwork visibly adapts to every theme.

### Verified
- `flutter analyze`: 0 issues.
- `flutter test`: 46 automated tests passing (including SVG asset existence, theme color-mapping with alpha preservation, and responsive full-width rendering).

## [0.0.4] - 2026-12-17

Offline luxury & minimal font suite (including OpenMono), customizable vector icon packs with micro-motion, and icon-only floating bookmark button.

### Added
- **Curated Offline Font Suite (8 SIL OFL Typeface Pairings)**: Bundled `Inter`, `Cormorant Garamond`, `Playfair Display`, `Newsreader`, `Plus Jakarta Sans`, `DM Sans`, and `OpenMono` (`anomalyco/openmono` v1.002) in `assets/fonts/` alongside `Noto Serif` and `Lato`, complete with live typographic specimen cards in Settings:
  - `Editorial`, `Apple Minimal`, `Luxury Couture`, `Maison Serif`, `Classic Book`, `Modern Luxury`, `Minimal Swiss`, and `OpenMono`.
- **Customizable Icon Packs & Micro-Motion (`ElaraIcon`)**: Integrated `hugeicons` (`HugeIconsStrokeRounded`) and `lucide_icons_flutter` (with compile-time tree-shaking) into a unified semantic icon system wired across navigation, Home, Explore, Daily Learning, Word Detail, Bookmarks, and Settings:
  - **Icon packs**: `HugeIcons` (`1.7px` rounded strokes), `Lucide` (crisp geometric lines), `Fine Line` (`1.2px` luxury hairline), and `Classic` (Material rounded).
  - **Icon animations**: `Morph` (spring state cross-morph & rotational toggles), `Lively` (elastic bounce, tilt impulse & hover lift), `Subtle` (gentle fade), and `Still` (zero motion; also honors OS Reduced Motion), plus an interactive **Preview motion** toggle in Settings.

### Changed
- **Icon-Only Home Bookmark Button**: Removed the text label from the Home floating bookmark button so it renders as a compact `50×50` frosted/accent icon-only action positioned cleanly above the bottom navigation bar.

### Verified
- `flutter analyze`: 0 issues.
- `flutter test`: 46 automated unit, database, migration, sync, layout geometry, font/icon customization, and widget tests passing.

## [0.0.3] - 2026-12-17

Dedicated Settings & visual customization studio, streamlined 3-tab navigation, responsive full-width Home visual plate with artwork variants, and cleaner Home/Profile ergonomics.

### Added
- **Theme & Color Palette Studio**: Added 5 harmonized Light & Dark color palettes (`Slate`, `Sage`, `Terracotta`, `Indigo`, `Monochrome`) persisted in `UserPreferences` and wired dynamically into `AppTheme.build` and memoized Riverpod theme providers.
- **Component Style Customization (`ElaraStyleTokens`)**: Added live persisted customization with an in-Settings live preview card and one-tap **Reset defaults**:
  - **Card surface**: `Tonal`, `Outlined`, `Elevated`, `Flat`
  - **Corner shape**: `Sharp`, `Balanced`, `Soft`
  - **Typography**: `Editorial`, `Modern Sans`, `Classic Book`
  - **Quote highlight**: `Underline`, `Soft Fill`, `Bold Accent`
  - **Navigation bar**: `Frosted Glass`, `Floating Pill`, `Solid Bar`
- **Home Visual Card Artwork Variants**: Added 6 offline theme-harmonized `VisualPlateVariant` styles (`Misty Valley`, `Coastal Mist`, `Quiet Dunes`, `Botanical`, `Editorial Arcs`, `Minimal Card`) with live miniature previews (`VisualPlatePreview`) in Settings.

### Changed
- **Home Top Bar & Floating Bookmark Pill**: Replaced the Profile icon in the Home top navbar with a direct **Settings** button, hid the IPA pronunciation/speaker row on Home for a cleaner editorial layout, and replaced the circular bookmark FAB with a frosted/accent floating pill (`Bookmark` / `Bookmarked`) positioned tightly above the bottom navigation bar.
- **Streamlined 3-Tab Shell & Focused Profile**: Simplified bottom navigation to **Home**, **Explore**, and **Profile**; removed Settings & Library links from Profile so Profile focuses exclusively on streaks, learned/saved counts, quiz accuracy, consistency, and Weekly Activity; moved **Saved bookmarks** (with live count) into Settings under **Library**.

### Fixed
- **Responsive Visual Card Width**: Fixed `AtmosphericMoodCard` shrink-wrapping to ~50% width inside left-aligned columns by enforcing full-width constraints (`minWidth: double.infinity`) and viewport-responsive height/typography via `LayoutBuilder`.
- **Bottom Clearance Spacing**: Eliminated double-counted bottom nav spacing on Home, Explore, and Profile so scrollable content and the floating bookmark pill sit cleanly above the bottom navigation bar without wasted whitespace.

### Removed
- Removed the Revision tab, `/revision` & `/revision/session/:bucket` routes, Home revision strip, `RevisionHubScreen`, and `RevisionSessionScreen`.

### Verified
- `flutter analyze`: 0 issues.
- `flutter test`: 46 automated unit, database, migration, sync, layout geometry, customization, and widget tests passing.

## [0.0.2] - 2026-12-16

Comprehensive security, data-integrity, algorithmic, and UI lifecycle hardening pass across the entire codebase.

### Security
- Locked down Supabase RPC `public.bump_content_version()` with `SET search_path = public, pg_temp` and `REVOKE EXECUTE ... FROM PUBLIC, anon, authenticated; GRANT ... TO service_role`, preventing public `anon` clients from bumping content versions.
- Added `published_at` publication tombstone tracking, `chk_published_not_deleted` constraint, and tightened Row Level Security policies on `words`, child relations, and `daily_lessons` so unreleased drafts never leak while retracted words always sync tombstones.
- Added `AFTER INSERT OR UPDATE OR DELETE` triggers on `synonyms`, `antonyms`, `examples`, and `phrases` to bump parent `words.updated_at` so child-table edits are always delivered during incremental sync.

### Fixed
- **Sync & Networking**: Added PostgREST `Range` pagination (preventing silent truncation at 1,000 rows), synchronous re-entrancy locking in `SyncService.syncContent()`, server-side watermark persistence, `lastSyncAt` updates on `upToDate` checks, `DifficultyLevel` normalization on persist, proper `Uri` construction, retry backoff with jitter + `Retry-After`, and `Dio.close()` resource cleanup.
- **Notifications**: Resolved the device's actual local timezone via `tz.timeZoneDatabase` (instead of defaulting to UTC), added DST-safe calendar-day rollover, registered Android `ScheduledNotificationReceiver` / `ScheduledNotificationBootReceiver` + `RECEIVE_BOOT_COMPLETED`, and returned a typed `ReminderScheduleResult` with automatic Settings switch rollback when permission is denied or unsupported.
- **Database & Storage**: Chunked SQL `IN (...)` queries below SQLite's 999-variable limit, escaped SQLite `LIKE` wildcards (`%`, `_`), filtered soft-deleted words and categories consistently across Revision, Bookmarks, Progress, and Vocabulary queries, moved native SQLite storage to `ApplicationSupport` (with automatic legacy migration from `Documents`), resolved Web `sqlite3.wasm` from root (`/sqlite3.wasm`), removed redundant indexes, switched v1 → v2 migrations to typed Drift `Migrator.addColumn`, and batched seeding with offline content upgrades.
- **Algorithms & Domain Logic**:
  - Replaced all 3 inconsistent/broken regexes with a unified morphological token matcher (`WordTextMatcher`) supporting explicit `[[...]]` markers and inflected multi-word idioms without prefix false positives.
  - Sanitized `QuizType.correctUsage` prompts so target words never leak (eliminating 8 bundled-word leaks), fixed same-POS distractor prioritization, randomized synonym/antonym/example selection, and moved deterministic deranged match shuffling into `QuizGenerator.generateMatchRound`.
  - Fixed `SpacedRepetitionEngine` `Hard` multiplier (`0.8`) so intervals genuinely shorten, anchored `nextReviewAt` to DST-safe local start-of-day, moved all ease/difficulty thresholds into `SpacedRepetitionConfig`, and added strict `YYYY-MM-DD` date validation + rogue-future-date-resistant streak anchoring in `ElaraDateUtils`.
  - Replaced hardcoded `'cat_*'` category hints with semantic `LearningGoal` matching + daily recency rotation, fixed `DriftRevisionRepository` transactional read-before-write, removed dead duplicate quiz ternary, and replaced timestamp quiz PKs with 128-bit random IDs.
- **Audio & UI Lifecycle**:
  - Fixed `just_audio` 2nd+ replay desync via `stop()`, URI scheme dispatch, timeout handling, and safe disposal.
  - Fixed unmounted `ref` crashes across 9 screens, permanent error-retry traps in `RevisionSessionScreen` and `BookmarkReviewScreen`, guaranteed `RenderFlex` overflow in `ProfileScreen`'s Weekly Activity chart, Explore pagination wipe on bookmark + filter/debounce race conditions, Bookmarks `.autoDispose` memory leak + missing debounce, Quiz dual-mode state & save-retry lockout, Daily Learning false completion, `WordReadingView` `didUpdateWidget` reset, and raw `RichText` Dynamic Type scaling.
  - Fixed dark-mode `onError` contrast (WCAG AA) and added GoRouter `redirect`, `refreshListenable`, `errorBuilder`, and disposal.

### Changed
- Unified `HomeScreen` with `ElaraWordExhibitContent`, extracted `ElaraGlassBottomBar`, `ElaraHighlightedText`, `WordSummaryTile`, `AppRoutes`, and `ElaraMoodPalette` (eliminating all raw `Color(0x...)` outside `lib/app/theme/`).
- Added the missing **Primary learning goal** selector in `SettingsScreen`, loaded the Privacy Policy directly from bundled `docs/PRIVACY_POLICY.md`, added Undo on bookmark removal, and added Drift table-scoped reactive invalidation ticks + scoped `todaySessionProvider` selectors.
- Made `AppTheme.light` and `AppTheme.dark` `static final` and wired background sync on connectivity restore and app resume.

### Removed
- Removed 3 unused `NotoSerifDisplay` font files (~1.7 MB dead asset bloat).

### Verified
- `flutter analyze`: 0 issues.
- `flutter test`: 44 automated unit, morphological matcher, database, migration, sync, and widget tests passing (including 1.5× font-scale overflow test).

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

[0.0.5]: https://github.com/aswin402/elara/compare/v0.0.4...v0.0.5
[0.0.4]: https://github.com/aswin402/elara/compare/v0.0.3...v0.0.4
[0.0.3]: https://github.com/aswin402/elara/compare/v0.0.2...v0.0.3
[0.0.2]: https://github.com/aswin402/elara/compare/v0.0.1...v0.0.2
[0.0.1]: https://github.com/aswin402/elara/releases/tag/v0.0.1

