-- Smart Diary: private photo storage. Run once in Supabase -> SQL Editor, BEFORE using photos.

-- 1. A private bucket, JPEG only, max 2 MB per file (the app shrinks photos to ~200 KB)
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('photos', 'photos', false, 2097152, array['image/jpeg'])
on conflict (id) do update set public = false, file_size_limit = 2097152, allowed_mime_types = array['image/jpeg'];

-- 2. Who can do what
drop policy if exists "photos read follows entry access" on storage.objects;
drop policy if exists "photos upload" on storage.objects;
drop policy if exists "photos delete" on storage.objects;

-- A photo can be viewed only by someone who can see the entry it belongs to
-- (files are stored under a folder named after the entry id, and entry access rules apply)
create policy "photos read follows entry access" on storage.objects for select to authenticated
  using (bucket_id = 'photos' and exists (select 1 from public.entries e where e.id::text = (storage.foldername(name))[1]));

create policy "photos upload" on storage.objects for insert to authenticated
  with check (bucket_id = 'photos');

create policy "photos delete" on storage.objects for delete to authenticated
  using (bucket_id = 'photos');
