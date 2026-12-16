# ELARA — Admin Content Management System Plan

This document specifies the web-based Admin CMS that manages ELARA's remote vocabulary catalog in Supabase without requiring mobile app releases.

## 1. Core Capabilities

1. **Vocabulary Editor**
   - Create, edit, and soft-delete/unpublish words (`published = false`, `deleted_at = now()`).
   - Structured sub-forms for definition, detailed meaning, real-world usage note, phonetic IPA, spoken pronunciation guide, audio asset upload (Supabase Storage), synonyms, antonyms, common phrases, and contextual example sentences.
   - Assign category (`categories.id`) and difficulty level (`beginner`, `intermediate`, `advanced`).
2. **Daily Lesson Scheduler**
   - Curate and order featured daily words in `daily_lessons` by date and difficulty.
3. **Bulk CSV / JSON Import**
   - Upload CSV or JSON bundles matching the schema of `assets/data/seed_vocabulary.json`.
   - Dry-run validation preview showing duplicate words, missing phonetics/examples, invalid category IDs, or overly long definitions before committing.
4. **Editorial Review Workflow (No Auto-Publishing)**
   - Every new or imported word enters as `review_status = 'draft'`, `published = false`.
   - Editors move entries to `in_review`, verify definitions, phonetics, examples, and tone, then approve (`review_status = 'approved'`).
   - Database constraint `chk_published_requires_approval` enforces at PostgreSQL level that unreviewed words can **never** be published automatically.
5. **Versioned Release Publishing**
   - Once approved entries are marked `published = true`, the admin triggers `select public.bump_content_version();` to increment `content_metadata.content_version` atomically.
   - Mobile clients detect the higher version on their next quiet sync and download only records with `updated_at > last_sync_at`.

## 2. Security & Access Control

- Admin CMS authenticates editors via Supabase Auth with an explicit `admin` custom claim / role table.
- Mobile apps exclusively use the public `SUPABASE_ANON_KEY`, restricted by PostgreSQL Row Level Security to `SELECT` on approved content only.
- Service-role credentials remain strictly server-side (Edge Functions / Admin backend) and are never distributed in client builds.

## 3. Content Validation Checklist

Before approving a word for publication:
- [ ] Unique word text (case-insensitive unique index verified).
- [ ] Accurate IPA transcription and natural pronunciation guide.
- [ ] Clear, simple primary definition (≤ 140 characters preferred).
- [ ] At least 2 contextual example sentences illustrating real-world usage.
- [ ] At least 2 synonyms and 1 antonym (where applicable).
- [ ] Assigned to a valid category and appropriate difficulty tier.
