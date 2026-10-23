-- Make yourself the creator (admin) of Ascension.
-- 1. Create your account in the app first (so your email exists in Supabase).
-- 2. Replace PUT-YOUR-EMAIL-HERE below with the exact email you signed up with. Keep the quote marks.
-- 3. Paste this into Supabase: SQL Editor > New query > Run.

insert into public.admins (user_id)
select id from auth.users where lower(email) = lower('raynyambo1@gmail.com')
on conflict do nothing;

-- This should list your email. If it is empty, the email did not match an account.
select u.email as creator_email from public.admins a join auth.users u on u.id = a.user_id;
