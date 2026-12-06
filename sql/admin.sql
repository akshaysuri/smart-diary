-- Smart Diary: admin role + app settings. Run in Supabase -> SQL Editor.

-- 1. Settings table (everyone signed in can read; only an admin can change)
create table if not exists app_settings (
  key text primary key,
  value jsonb not null,
  updated_at timestamptz not null default now()
);
alter table app_settings enable row level security;
insert into app_settings (key, value) values ('sharing', 'false'::jsonb) on conflict (key) do nothing;

drop policy if exists "settings read" on app_settings;
drop policy if exists "settings insert admin" on app_settings;
drop policy if exists "settings update admin" on app_settings;
create policy "settings read" on app_settings for select to authenticated using (true);
create policy "settings insert admin" on app_settings for insert to authenticated
  with check ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');
create policy "settings update admin" on app_settings for update to authenticated
  using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin')
  with check ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

-- 2. Make yourself the admin. Replace the email with the one you log in with, then run.
--    (This role can only be set here or in the Supabase dashboard, never from the app.)
update auth.users
   set raw_app_meta_data = coalesce(raw_app_meta_data, '{}'::jsonb) || '{"role":"admin"}'::jsonb
 where email = 'akshayoffer@gmail.com';

-- Check: your row should show {"role": "admin", ...}
select email, raw_app_meta_data from auth.users;

-- After running: sign out of the app and sign in again so your login picks up the admin role.
