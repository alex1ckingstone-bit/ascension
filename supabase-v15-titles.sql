-- Ascension v15: lets members show an achievement title next to their name in Community.
-- Run this once in Supabase: open your project, go to SQL Editor, paste everything, click Run.
alter table public.profiles add column if not exists title text;
alter table public.profiles drop constraint if exists profiles_title_len;
alter table public.profiles add constraint profiles_title_len check (title is null or char_length(title) <= 40);
