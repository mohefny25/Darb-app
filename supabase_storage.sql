-- ── Avatars storage bucket ────────────────────────────────────────────────────
-- Run this in Supabase → SQL Editor

insert into storage.buckets (id, name, public)
values ('avatars', 'avatars', true)
on conflict (id) do nothing;

-- Drop old policies to avoid conflicts on re-run
drop policy if exists "avatars_insert_own"    on storage.objects;
drop policy if exists "avatars_select_public" on storage.objects;
drop policy if exists "avatars_update_own"    on storage.objects;
drop policy if exists "avatars_delete_own"    on storage.objects;

-- Authenticated users can upload to the avatars bucket
create policy "avatars_insert_own" on storage.objects
  for insert to authenticated
  with check (bucket_id = 'avatars');

-- Anyone can view avatar images (required for public URLs)
create policy "avatars_select_public" on storage.objects
  for select to public
  using (bucket_id = 'avatars');

-- Authenticated users can replace their avatar
create policy "avatars_update_own" on storage.objects
  for update to authenticated
  using (bucket_id = 'avatars');

-- Authenticated users can delete their avatar
create policy "avatars_delete_own" on storage.objects
  for delete to authenticated
  using (bucket_id = 'avatars');
