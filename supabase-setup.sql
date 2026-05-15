-- ============================================================
-- Creative Expansion Plan — Supabase one-time setup
-- ============================================================
-- 1. Open https://supabase.com/dashboard → your project
-- 2. Sidebar → SQL Editor → New query
-- 3. Paste everything below, then click "Run"
-- 4. You should see "Success. No rows returned."
-- ============================================================

-- (1) Create the table that stores the whole board state
create table if not exists public.boards (
  id          text primary key,
  state       jsonb not null default '{}'::jsonb,
  client_id   text,
  updated_at  timestamptz default now()
);

-- (2) Turn on Row-Level Security
alter table public.boards enable row level security;

-- (3) Allow anonymous read/write using the publishable key
--     Drop any older copies of the policies so this is safe to re-run.
drop policy if exists "boards_select" on public.boards;
drop policy if exists "boards_insert" on public.boards;
drop policy if exists "boards_update" on public.boards;

create policy "boards_select" on public.boards for select using (true);
create policy "boards_insert" on public.boards for insert with check (true);
create policy "boards_update" on public.boards for update using (true) with check (true);

-- (4) Enable Realtime so every teammate gets live updates over WebSocket.
--     This may error with "relation is already member of publication" the
--     second time you run it — that error is harmless, just ignore it.
alter publication supabase_realtime add table public.boards;
