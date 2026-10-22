-- Ascension sync: run this once in Supabase (SQL Editor > New query > paste > Run).
-- It creates one private row per signed-in person. Nobody can read anyone else's row.

create table if not exists public.ascension_state (
  user_id    uuid primary key references auth.users (id) on delete cascade,
  data       jsonb  not null,
  updated_at bigint not null default 0
);

alter table public.ascension_state enable row level security;

drop policy if exists "own row: read"   on public.ascension_state;
drop policy if exists "own row: insert" on public.ascension_state;
drop policy if exists "own row: update" on public.ascension_state;

create policy "own row: read"   on public.ascension_state for select to authenticated
  using (user_id = auth.uid());
create policy "own row: insert" on public.ascension_state for insert to authenticated
  with check (user_id = auth.uid());
create policy "own row: update" on public.ascension_state for update to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

grant select, insert, update on public.ascension_state to authenticated;
