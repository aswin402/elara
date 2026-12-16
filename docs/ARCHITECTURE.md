# ELARA — Architecture & Architectural Decision Records

## 1. Layered Feature-First Architecture

```
lib/
├── main.dart                    # Synchronous prefs bootstrap + offline SQLite seeding
├── app/
│   ├── app.dart                 # Root MaterialApp.router + quiet post-frame background sync
│   ├── router.dart              # GoRouter 4-tab StatefulShellRoute + full-screen flows
│   ├── theme/                   # Material 3 Light/Dark design tokens & ElaraColors extension
│   └── constants/               # Brand copy, build-time --dart-define Supabase config
├── core/
│   ├── database/                # Drift AppDatabase, normalized tables, v1->v2 migrations, seeder
│   ├── network/                 # ConnectivityNetworkInfo + Dio Supabase REST client
│   ├── sync/                    # Transactional incremental ContentSyncApplier & SyncService
│   ├── notifications/           # Opt-in daily local reminder notifications
│   ├── errors/                  # Typed AppException hierarchy
│   ├── utils/                   # Timezone-safe ElaraDateUtils + audio PronunciationService
│   └── widgets/                 # Reusable editorial UI primitives
├── features/
│   ├── onboarding/
│   ├── home/
│   ├── vocabulary/
│   ├── learning/
│   ├── revision/
│   ├── quiz/
│   ├── bookmarks/
│   ├── explore/
│   ├── progress/
│   └── settings/
└── shared/
    ├── models/                  # Freezed + json_serializable immutable models
    ├── providers/               # Centralized Riverpod DI & reactive SQLite providers
    └── widgets/                 # Shared WordReadingView book-page renderer
```

## 2. Key Architectural Decisions (ADRs)

### ADR-01: Local-First SQLite (Drift) as Single Source of Truth for UI Reads
- **Decision**: All UI queries (daily sessions, search, A–Z browse, filters, quizzes, bookmarks, progress, revision) read strictly from local SQLite via Drift repositories.
- **Rationale**: Guarantees sub-frame response times, instant launch, offline reliability on flights or poor networks, and zero spinners blocked on remote APIs.
- **Separation of Concerns**: Remotely managed tables (`categories`, `words`, `synonyms`, `antonyms`, `examples`, `phrases`) are strictly decoupled from user-owned tables (`user_progress`, `bookmarks`, `quiz_results`, `daily_activity`, `daily_lessons`).

### ADR-02: Transactional Incremental Sync with Primary-Key Preservation
- **Decision**: `ContentSyncApplier` updates existing words in-place (`UPDATE`) rather than `DELETE + INSERT`, and handles removals via soft deletion (`published = false`, `deleted_at != null`). `app_metadata.content_version` is updated inside the **same** SQLite transaction as the word rows.
- **Rationale**: Preserves foreign-key references in `bookmarks` and `user_progress`, ensures interrupted downloads leave local content untouched and retryable, and prevents duplicate entries.

### ADR-03: Timezone-Safe Calendar-Date Streaks
- **Decision**: Daily activity and streak days are stored as local `YYYY-MM-DD` strings (`daily_activity.date`), and day arithmetic runs over UTC calendar components (`ElaraDateUtils.calendarDaysBetween`) to avoid DST 23h/25h drift.
- **Rationale**: Being offline never breaks a streak, and crossing time zones westward (where a recently completed day briefly appears 1 day ahead of the local clock) preserves the unbroken streak cleanly.

### ADR-04: Configurable SM-2-Inspired Spaced Repetition
- **Decision**: `SpacedRepetitionEngine` is a pure, deterministic domain service taking `SpacedRepetitionConfig`, previous `WordProgressModel`, and `ReviewConfidence` (`forgot`, `hard`, `good`, `easy`).
- **Rationale**: Simple to reason about, transparent to learners, configurable without schema changes, and straightforward to unit-test thoroughly.

### ADR-05: Bundled Offline Licensed Typography
- **Decision**: Bundle SIL Open Font License fonts (`NotoSerifDisplay`, `NotoSerif`, `Lato`, `NotoSansIPA`) in `assets/fonts/`.
- **Rationale**: Eliminates runtime font fetches on fresh offline installs, guarantees complete IPA phonetic rendering across Android and iOS devices, and prevents font-swap layout shifts.
