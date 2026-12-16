-- =============================================================================
-- ELARA — Supabase PostgreSQL Schema & Row Level Security (Migration 001)
-- =============================================================================
-- Public vocabulary content is strictly READ-ONLY for client apps (anon role).
-- Admin content publishing happens exclusively through authenticated admin
-- workflows or service-role backend processes (NEVER embedded in mobile apps).

create extension if not exists "pgcrypto";

-- -----------------------------------------------------------------------------
-- 1. Content versioning singleton
-- -----------------------------------------------------------------------------
create table if not exists public.content_metadata (
  id integer primary key check (id = 1),
  content_version integer not null default 1 check (content_version >= 1),
  min_schema_version integer not null default 2 check (min_schema_version >= 1),
  updated_at timestamptz not null default now()
);

insert into public.content_metadata (id, content_version, min_schema_version)
values (1, 1, 2)
on conflict (id) do nothing;

-- -----------------------------------------------------------------------------
-- 2. Categories
-- -----------------------------------------------------------------------------
create table if not exists public.categories (
  id text primary key,
  name text not null,
  description text not null default '',
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create index if not exists idx_categories_updated_at on public.categories (updated_at);

-- -----------------------------------------------------------------------------
-- 3. Words (versioned, soft-deletable, review-gated via review_status)
-- -----------------------------------------------------------------------------
create table if not exists public.words (
  id text primary key,
  word text not null,
  pronunciation text not null default '',
  phonetic text not null default '',
  part_of_speech text not null default '',
  definition text not null,
  detailed_meaning text not null default '',
  usage text not null default '',
  difficulty text not null check (difficulty in ('beginner', 'intermediate', 'advanced')),
  category_id text not null references public.categories (id) on update cascade,
  audio_url text,
  review_status text not null default 'draft' check (review_status in ('draft', 'in_review', 'approved')),
  published boolean not null default false,
  published_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  constraint chk_published_requires_approval check (not published or review_status = 'approved'),
  constraint chk_published_not_deleted check (not published or deleted_at is null)
);

create unique index if not exists idx_words_unique_word_ci
  on public.words (lower(word))
  where deleted_at is null;
create index if not exists idx_words_category_id on public.words (category_id);
create index if not exists idx_words_difficulty on public.words (difficulty);
create index if not exists idx_words_updated_at on public.words (updated_at);
create index if not exists idx_words_published on public.words (published) where deleted_at is null;

-- -----------------------------------------------------------------------------
-- 4. Word linguistic relations
-- -----------------------------------------------------------------------------
create table if not exists public.synonyms (
  id text primary key,
  word_id text not null references public.words (id) on delete cascade,
  synonym text not null
);
create index if not exists idx_synonyms_word_id on public.synonyms (word_id);

create table if not exists public.antonyms (
  id text primary key,
  word_id text not null references public.words (id) on delete cascade,
  antonym text not null
);
create index if not exists idx_antonyms_word_id on public.antonyms (word_id);

create table if not exists public.examples (
  id text primary key,
  word_id text not null references public.words (id) on delete cascade,
  sentence text not null,
  explanation text not null default ''
);
create index if not exists idx_examples_word_id on public.examples (word_id);

create table if not exists public.phrases (
  id text primary key,
  word_id text not null references public.words (id) on delete cascade,
  phrase text not null,
  meaning text not null default '',
  example text not null default ''
);
create index if not exists idx_phrases_word_id on public.phrases (word_id);

-- -----------------------------------------------------------------------------
-- 5. Curated Daily Lessons Schedule (optional remote editorial schedule)
-- -----------------------------------------------------------------------------
create table if not exists public.daily_lessons (
  id text primary key,
  lesson_date date not null,
  word_id text not null references public.words (id) on delete cascade,
  difficulty text not null check (difficulty in ('beginner', 'intermediate', 'advanced')),
  position integer not null default 0,
  updated_at timestamptz not null default now(),
  unique (lesson_date, word_id)
);
create index if not exists idx_daily_lessons_date on public.daily_lessons (lesson_date);

-- -----------------------------------------------------------------------------
-- 6. Automatic updated_at, publication tombstone & child-relation triggers
-- -----------------------------------------------------------------------------
create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create or replace function public.stamp_word_published_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if new.published = true and new.published_at is null then
    new.published_at = now();
  end if;
  return new;
end;
$$;

-- Propagate child edits (synonyms, antonyms, examples, phrases) to parent
-- words.updated_at so incremental sync always delivers updated relations.
create or replace function public.touch_parent_word_updated_at()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  target_word_id text;
begin
  target_word_id := coalesce(new.word_id, old.word_id);
  if target_word_id is not null then
    update public.words set updated_at = now() where id = target_word_id;
  end if;
  return coalesce(new, old);
end;
$$;

drop trigger if exists trg_categories_updated_at on public.categories;
create trigger trg_categories_updated_at
  before update on public.categories
  for each row execute function public.set_updated_at();

drop trigger if exists trg_words_updated_at on public.words;
create trigger trg_words_updated_at
  before update on public.words
  for each row execute function public.set_updated_at();

drop trigger if exists trg_words_published_at on public.words;
create trigger trg_words_published_at
  before insert or update on public.words
  for each row execute function public.stamp_word_published_at();

drop trigger if exists trg_daily_lessons_updated_at on public.daily_lessons;
create trigger trg_daily_lessons_updated_at
  before update on public.daily_lessons
  for each row execute function public.set_updated_at();

drop trigger if exists trg_synonyms_touch_word on public.synonyms;
create trigger trg_synonyms_touch_word
  after insert or update or delete on public.synonyms
  for each row execute function public.touch_parent_word_updated_at();

drop trigger if exists trg_antonyms_touch_word on public.antonyms;
create trigger trg_antonyms_touch_word
  after insert or update or delete on public.antonyms
  for each row execute function public.touch_parent_word_updated_at();

drop trigger if exists trg_examples_touch_word on public.examples;
create trigger trg_examples_touch_word
  after insert or update or delete on public.examples
  for each row execute function public.touch_parent_word_updated_at();

drop trigger if exists trg_phrases_touch_word on public.phrases;
create trigger trg_phrases_touch_word
  after insert or update or delete on public.phrases
  for each row execute function public.touch_parent_word_updated_at();

-- Helper RPC for service-role / admin publishing only.
create or replace function public.bump_content_version()
returns integer
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  next_ver integer;
begin
  update public.content_metadata
  set content_version = content_version + 1,
      updated_at = now()
  where id = 1
  returning content_version into next_ver;
  return next_ver;
end;
$$;

revoke execute on function public.bump_content_version() from public, anon, authenticated;
grant execute on function public.bump_content_version() to service_role;

revoke execute on function public.touch_parent_word_updated_at() from public, anon, authenticated;

-- -----------------------------------------------------------------------------
-- 7. Strict Row Level Security (Read-Only for anon / mobile clients)
-- -----------------------------------------------------------------------------
alter table public.content_metadata enable row level security;
alter table public.categories enable row level security;
alter table public.words enable row level security;
alter table public.synonyms enable row level security;
alter table public.antonyms enable row level security;
alter table public.examples enable row level security;
alter table public.phrases enable row level security;
alter table public.daily_lessons enable row level security;

create policy "Public read content_metadata"
  on public.content_metadata for select
  to anon, authenticated
  using (true);

create policy "Public read categories"
  on public.categories for select
  to anon, authenticated
  using (true);

-- Clients can read currently published words AND previously published tombstones
-- (published_at is not null), while unreleased drafts and unapproved reviews
-- remain strictly invisible even if pre-approved.
create policy "Public read published or tombstoned words"
  on public.words for select
  to anon, authenticated
  using (
    (published = true and review_status = 'approved' and deleted_at is null)
    or published_at is not null
  );

create policy "Public read synonyms of visible words"
  on public.synonyms for select
  to anon, authenticated
  using (
    exists (
      select 1 from public.words w
      where w.id = synonyms.word_id
        and ((w.published = true and w.review_status = 'approved' and w.deleted_at is null)
             or w.published_at is not null)
    )
  );

create policy "Public read antonyms of visible words"
  on public.antonyms for select
  to anon, authenticated
  using (
    exists (
      select 1 from public.words w
      where w.id = antonyms.word_id
        and ((w.published = true and w.review_status = 'approved' and w.deleted_at is null)
             or w.published_at is not null)
    )
  );

create policy "Public read examples of visible words"
  on public.examples for select
  to anon, authenticated
  using (
    exists (
      select 1 from public.words w
      where w.id = examples.word_id
        and ((w.published = true and w.review_status = 'approved' and w.deleted_at is null)
             or w.published_at is not null)
    )
  );

create policy "Public read phrases of visible words"
  on public.phrases for select
  to anon, authenticated
  using (
    exists (
      select 1 from public.words w
      where w.id = phrases.word_id
        and ((w.published = true and w.review_status = 'approved' and w.deleted_at is null)
             or w.published_at is not null)
    )
  );

create policy "Public read daily_lessons of published words"
  on public.daily_lessons for select
  to anon, authenticated
  using (
    exists (
      select 1 from public.words w
      where w.id = daily_lessons.word_id
        and w.published = true
        and w.review_status = 'approved'
        and w.deleted_at is null
    )
  );
