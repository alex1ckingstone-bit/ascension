-- Ascension database setup (sync + community).
-- Run this once in Supabase: SQL Editor > New query > paste everything > Run.
-- It is safe to run again later: running it twice changes nothing.

------------------------------------------------------------------
-- 1. Each person's private copy of their own data (sync)
------------------------------------------------------------------
create table if not exists public.ascension_state (
  user_id    uuid primary key references auth.users (id) on delete cascade,
  data       jsonb  not null,
  updated_at bigint not null default 0
);
alter table public.ascension_state enable row level security;

drop policy if exists "own row: read"   on public.ascension_state;
drop policy if exists "own row: insert" on public.ascension_state;
drop policy if exists "own row: update" on public.ascension_state;
create policy "own row: read"   on public.ascension_state for select to authenticated using (user_id = auth.uid());
create policy "own row: insert" on public.ascension_state for insert to authenticated with check (user_id = auth.uid());
create policy "own row: update" on public.ascension_state for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
grant select, insert, update on public.ascension_state to authenticated;

------------------------------------------------------------------
-- 2. Creators (admins). Only you can add one, from the SQL Editor.
------------------------------------------------------------------
create table if not exists public.admins (
  user_id uuid primary key references auth.users (id) on delete cascade
);
alter table public.admins enable row level security;
drop policy if exists "admins are visible" on public.admins;
create policy "admins are visible" on public.admins for select to authenticated using (true);
grant select on public.admins to authenticated;

create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.admins where user_id = auth.uid());
$$;
grant execute on function public.is_admin() to authenticated;

------------------------------------------------------------------
-- 3. Community profiles (name, level, XP). Visible to members who share.
------------------------------------------------------------------
create table if not exists public.profiles (
  user_id        uuid primary key references auth.users (id) on delete cascade,
  handle         text not null check (char_length(handle) between 2 and 30),
  level          int  not null default 1,
  xp             int  not null default 0,
  streak         int  not null default 0,
  share_progress boolean not null default true,
  updated_at     timestamptz not null default now()
);
alter table public.profiles add column if not exists week_xp int not null default 0;
create unique index if not exists profiles_handle_unique on public.profiles (lower(handle));
alter table public.profiles enable row level security;
drop policy if exists "profiles: read"   on public.profiles;
drop policy if exists "profiles: insert" on public.profiles;
drop policy if exists "profiles: update" on public.profiles;
create policy "profiles: read"   on public.profiles for select to authenticated
  using (share_progress or user_id = auth.uid() or public.is_admin());
create policy "profiles: insert" on public.profiles for insert to authenticated with check (user_id = auth.uid());
create policy "profiles: update" on public.profiles for update to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());
grant select, insert, update on public.profiles to authenticated;

------------------------------------------------------------------
-- 4. Detailed progress and "online now". Only the person and creators can read it.
------------------------------------------------------------------
create table if not exists public.profile_stats (
  user_id   uuid primary key references auth.users (id) on delete cascade,
  last_seen timestamptz not null default now(),
  stats     jsonb not null default '{}'::jsonb,
  constraint stats_not_huge check (pg_column_size(stats) < 60000)
);
alter table public.profile_stats enable row level security;
drop policy if exists "stats: read"   on public.profile_stats;
drop policy if exists "stats: insert" on public.profile_stats;
drop policy if exists "stats: update" on public.profile_stats;
create policy "stats: read"   on public.profile_stats for select to authenticated
  using (user_id = auth.uid() or public.is_admin());
create policy "stats: insert" on public.profile_stats for insert to authenticated with check (user_id = auth.uid());
create policy "stats: update" on public.profile_stats for update to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());
grant select, insert, update on public.profile_stats to authenticated;

------------------------------------------------------------------
-- 5. Lessons. Everyone reads published ones. Members can suggest; creators approve.
------------------------------------------------------------------
create table if not exists public.lessons (
  id            uuid primary key default gen_random_uuid(),
  title         text not null check (char_length(title) between 2 and 140),
  topic         text not null default 'general',
  body          text not null check (char_length(body) between 1 and 20000),
  author_id     uuid not null references auth.users (id) on delete cascade,
  author_handle text not null default '',
  status        text not null default 'pending' check (status in ('pending', 'published')),
  created_at    timestamptz not null default now()
);
alter table public.lessons enable row level security;
drop policy if exists "lessons: read"   on public.lessons;
drop policy if exists "lessons: insert" on public.lessons;
drop policy if exists "lessons: update" on public.lessons;
drop policy if exists "lessons: delete" on public.lessons;
create policy "lessons: read" on public.lessons for select to authenticated
  using (status = 'published' or author_id = auth.uid() or public.is_admin());
create policy "lessons: insert" on public.lessons for insert to authenticated
  with check (author_id = auth.uid() and (status = 'pending' or public.is_admin()));
create policy "lessons: update" on public.lessons for update to authenticated
  using (public.is_admin()) with check (public.is_admin());
create policy "lessons: delete" on public.lessons for delete to authenticated
  using (public.is_admin() or (author_id = auth.uid() and status = 'pending'));
grant select, insert, update, delete on public.lessons to authenticated;

------------------------------------------------------------------
-- 6. Community feed: tips, questions, philosophy, wins, and replies.
------------------------------------------------------------------
create table if not exists public.posts (
  id            uuid primary key default gen_random_uuid(),
  author_id     uuid not null references auth.users (id) on delete cascade,
  author_handle text not null default '',
  kind          text not null default 'tip',
  area          text not null default 'general',
  body          text not null check (char_length(body) between 1 and 4000),
  created_at    timestamptz not null default now()
);
alter table public.posts drop constraint if exists posts_kind_check;
alter table public.posts add constraint posts_kind_check check (kind in ('tip', 'question', 'philosophy', 'win', 'announcement'));
alter table public.posts enable row level security;
drop policy if exists "posts: read"   on public.posts;
drop policy if exists "posts: insert" on public.posts;
drop policy if exists "posts: delete" on public.posts;
create policy "posts: read"   on public.posts for select to authenticated using (true);
create policy "posts: insert" on public.posts for insert to authenticated
  with check (author_id = auth.uid() and (kind <> 'announcement' or public.is_admin()));
create policy "posts: delete" on public.posts for delete to authenticated using (author_id = auth.uid() or public.is_admin());
grant select, insert, delete on public.posts to authenticated;

create table if not exists public.replies (
  id            uuid primary key default gen_random_uuid(),
  post_id       uuid not null references public.posts (id) on delete cascade,
  author_id     uuid not null references auth.users (id) on delete cascade,
  author_handle text not null default '',
  body          text not null check (char_length(body) between 1 and 2000),
  created_at    timestamptz not null default now()
);
create index if not exists replies_post_idx on public.replies (post_id, created_at);
alter table public.replies enable row level security;
drop policy if exists "replies: read"   on public.replies;
drop policy if exists "replies: insert" on public.replies;
drop policy if exists "replies: delete" on public.replies;
create policy "replies: read"   on public.replies for select to authenticated using (true);
create policy "replies: insert" on public.replies for insert to authenticated with check (author_id = auth.uid());
create policy "replies: delete" on public.replies for delete to authenticated using (author_id = auth.uid() or public.is_admin());
grant select, insert, delete on public.replies to authenticated;

------------------------------------------------------------------
-- 7. "Helpful" votes on posts and lessons
------------------------------------------------------------------
create table if not exists public.reactions (
  target_id uuid not null,
  user_id   uuid not null references auth.users (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (target_id, user_id)
);
alter table public.reactions enable row level security;
drop policy if exists "reactions: read"   on public.reactions;
drop policy if exists "reactions: insert" on public.reactions;
drop policy if exists "reactions: delete" on public.reactions;
create policy "reactions: read"   on public.reactions for select to authenticated using (true);
create policy "reactions: insert" on public.reactions for insert to authenticated with check (user_id = auth.uid());
create policy "reactions: delete" on public.reactions for delete to authenticated using (user_id = auth.uid());
grant select, insert, delete on public.reactions to authenticated;

------------------------------------------------------------------
-- 8. Let the app read these tables through the API
------------------------------------------------------------------
grant usage on schema public to authenticated;

------------------------------------------------------------------
-- 9. Names on posts always come from the person's real profile (nobody can sign as someone else)
------------------------------------------------------------------
create or replace function public.stamp_author() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  select handle into new.author_handle from public.profiles where user_id = new.author_id;
  if new.author_handle is null then
    raise exception 'Choose your name in Ascension before posting.';
  end if;
  return new;
end;
$$;
drop trigger if exists stamp_author_lessons on public.lessons;
drop trigger if exists stamp_author_posts   on public.posts;
drop trigger if exists stamp_author_replies on public.replies;
create trigger stamp_author_lessons before insert on public.lessons for each row execute function public.stamp_author();
create trigger stamp_author_posts   before insert on public.posts   for each row execute function public.stamp_author();
create trigger stamp_author_replies before insert on public.replies for each row execute function public.stamp_author();

------------------------------------------------------------------
-- 10. Messages between members (text now; "kind" leaves room for calls and video later)
------------------------------------------------------------------
create table if not exists public.messages (
  id               uuid primary key default gen_random_uuid(),
  sender_id        uuid not null references auth.users (id) on delete cascade,
  recipient_id     uuid not null references auth.users (id) on delete cascade,
  sender_handle    text not null default '',
  recipient_handle text not null default '',
  kind             text not null default 'text',
  body             text not null check (char_length(body) between 1 and 2000),
  created_at       timestamptz not null default now(),
  read_at          timestamptz
);
alter table public.messages drop constraint if exists messages_not_self;
alter table public.messages add constraint messages_not_self check (sender_id <> recipient_id);
alter table public.messages drop constraint if exists messages_kind_check;
alter table public.messages add constraint messages_kind_check check (kind in ('text', 'call', 'video'));
create index if not exists messages_inbox_idx on public.messages (recipient_id, created_at desc);
create index if not exists messages_sent_idx  on public.messages (sender_id, created_at desc);

create table if not exists public.blocks (
  blocker_id uuid not null references auth.users (id) on delete cascade,
  blocked_id uuid not null references auth.users (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (blocker_id, blocked_id)
);
alter table public.blocks enable row level security;
drop policy if exists "blocks: read"   on public.blocks;
drop policy if exists "blocks: insert" on public.blocks;
drop policy if exists "blocks: delete" on public.blocks;
create policy "blocks: read"   on public.blocks for select to authenticated using (blocker_id = auth.uid());
create policy "blocks: insert" on public.blocks for insert to authenticated with check (blocker_id = auth.uid() and blocked_id <> auth.uid());
create policy "blocks: delete" on public.blocks for delete to authenticated using (blocker_id = auth.uid());
grant select, insert, delete on public.blocks to authenticated;

create or replace function public.is_blocked(sender uuid, recipient uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.blocks where blocker_id = recipient and blocked_id = sender);
$$;
grant execute on function public.is_blocked(uuid, uuid) to authenticated;

alter table public.messages enable row level security;
drop policy if exists "messages: read"   on public.messages;
drop policy if exists "messages: insert" on public.messages;
drop policy if exists "messages: mark read" on public.messages;
drop policy if exists "messages: delete" on public.messages;
create policy "messages: read" on public.messages for select to authenticated
  using (sender_id = auth.uid() or recipient_id = auth.uid());
create policy "messages: insert" on public.messages for insert to authenticated
  with check (sender_id = auth.uid() and kind = 'text' and not public.is_blocked(sender_id, recipient_id));
create policy "messages: mark read" on public.messages for update to authenticated
  using (recipient_id = auth.uid()) with check (recipient_id = auth.uid());
create policy "messages: delete" on public.messages for delete to authenticated using (sender_id = auth.uid());
revoke update on public.messages from authenticated;
grant select, insert, delete on public.messages to authenticated;
grant update (read_at) on public.messages to authenticated;

create or replace function public.stamp_message() returns trigger
language plpgsql security definer set search_path = public as $$
declare recent int;
begin
  select handle into new.sender_handle from public.profiles where user_id = new.sender_id;
  if new.sender_handle is null then raise exception 'Choose your name in Ascension before sending messages.'; end if;
  select handle into new.recipient_handle from public.profiles where user_id = new.recipient_id;
  if new.recipient_handle is null then raise exception 'That person has not finished joining yet.'; end if;
  select count(*) into recent from public.messages where sender_id = new.sender_id and created_at > now() - interval '1 minute';
  if recent >= 20 then raise exception 'Slow down a little. Try again in a minute.'; end if;
  return new;
end;
$$;
drop trigger if exists stamp_message_trg on public.messages;
create trigger stamp_message_trg before insert on public.messages for each row execute function public.stamp_message();

------------------------------------------------------------------
-- 11. Arena: fighter cards and battles between members
------------------------------------------------------------------
create table if not exists public.fighters (
  user_id    uuid primary key references auth.users (id) on delete cascade,
  handle     text not null default '',
  power      int  not null default 0,
  card       jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  constraint fighter_card_small check (pg_column_size(card) < 20000)
);
alter table public.fighters enable row level security;
drop policy if exists "fighters: read"   on public.fighters;
drop policy if exists "fighters: insert" on public.fighters;
drop policy if exists "fighters: update" on public.fighters;
create policy "fighters: read" on public.fighters for select to authenticated
  using (user_id = auth.uid() or public.is_admin()
         or exists (select 1 from public.profiles p where p.user_id = fighters.user_id and p.share_progress));
create policy "fighters: insert" on public.fighters for insert to authenticated with check (user_id = auth.uid());
create policy "fighters: update" on public.fighters for update to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());
grant select, insert, update on public.fighters to authenticated;

create or replace function public.stamp_fighter() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  select handle into new.handle from public.profiles where user_id = new.user_id;
  if new.handle is null then raise exception 'Choose your name in Ascension first.'; end if;
  new.power := greatest(0, least(100000, coalesce(new.power, 0)));
  new.updated_at := now();
  return new;
end;
$$;
drop trigger if exists stamp_fighter_trg on public.fighters;
create trigger stamp_fighter_trg before insert or update on public.fighters for each row execute function public.stamp_fighter();

create table if not exists public.battles (
  id            uuid primary key default gen_random_uuid(),
  challenger_id uuid not null references auth.users (id) on delete cascade,
  defender_id   uuid not null references auth.users (id) on delete cascade,
  c_handle      text not null default '',
  d_handle      text not null default '',
  c_card        jsonb not null default '{}'::jsonb,
  d_card        jsonb not null default '{}'::jsonb,
  seed          int  not null,
  winner_id     uuid not null,
  c_reward      int  not null default 0,
  d_reward      int  not null default 0,
  created_at    timestamptz not null default now(),
  constraint battles_not_self check (challenger_id <> defender_id),
  constraint battles_winner_is_fighter check (winner_id = challenger_id or winner_id = defender_id)
);
create index if not exists battles_c_idx on public.battles (challenger_id, created_at desc);
create index if not exists battles_d_idx on public.battles (defender_id, created_at desc);
alter table public.battles enable row level security;
drop policy if exists "battles: read"   on public.battles;
drop policy if exists "battles: insert" on public.battles;
create policy "battles: read" on public.battles for select to authenticated
  using (challenger_id = auth.uid() or defender_id = auth.uid() or public.is_admin());
create policy "battles: insert" on public.battles for insert to authenticated
  with check (challenger_id = auth.uid() and not public.is_blocked(challenger_id, defender_id));
revoke all on public.battles from authenticated;
grant select, insert on public.battles to authenticated;

-- The server decides the names, the fighter cards that were fought, the daily limit and the coin rewards.
create or replace function public.stamp_battle() returns trigger
language plpgsql security definer set search_path = public as $$
declare cp int; dp int; recent int; pair int; wp int; lp int; win_reward int;
begin
  select handle into new.c_handle from public.profiles where user_id = new.challenger_id;
  select handle into new.d_handle from public.profiles where user_id = new.defender_id;
  if new.c_handle is null or new.d_handle is null then raise exception 'Both fighters need a name first.'; end if;
  select card, power into new.c_card, cp from public.fighters where user_id = new.challenger_id;
  if not found then raise exception 'Open the Arena once so your fighter card is saved.'; end if;
  select card, power into new.d_card, dp from public.fighters where user_id = new.defender_id;
  if not found then raise exception 'That person has not entered the Arena yet.'; end if;
  select count(*) into recent from public.battles where challenger_id = new.challenger_id and created_at > now() - interval '24 hours';
  if recent >= 5 then raise exception 'You have used your 5 challenges for today. Come back tomorrow.'; end if;
  select count(*) into pair from public.battles where created_at > now() - interval '1 hour'
    and ((challenger_id = new.challenger_id and defender_id = new.defender_id) or (challenger_id = new.defender_id and defender_id = new.challenger_id));
  if pair > 0 then raise exception 'You two already fought within the last hour.'; end if;
  if new.winner_id = new.challenger_id then wp := cp; lp := dp; else wp := dp; lp := cp; end if;
  win_reward := least(40, 10 + greatest(0, (lp - wp) / 10));
  new.c_reward := case when new.winner_id = new.challenger_id then win_reward else 2 end;
  new.d_reward := case when new.winner_id = new.defender_id then win_reward else 2 end;
  return new;
end;
$$;
drop trigger if exists stamp_battle_trg on public.battles;
create trigger stamp_battle_trg before insert on public.battles for each row execute function public.stamp_battle();
