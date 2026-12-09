-- Hito 2 (ampliacion): descripcion (bio <= 250) y banner de perfil (bucket banners).

alter table public.profiles
  add column if not exists bio text not null default '',
  add column if not exists banner_url text;

alter table public.profiles
  drop constraint if exists profiles_bio_length;

alter table public.profiles
  add constraint profiles_bio_length check (char_length(bio) <= 250);

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'banners',
  'banners',
  true,
  5242880,
  array['image/jpeg', 'image/png', 'image/webp']
)
on conflict (id) do update
set public = excluded.public,
    file_size_limit = excluded.file_size_limit,
    allowed_mime_types = excluded.allowed_mime_types;

create policy "banners_select_public"
  on storage.objects
  for select
  to anon, authenticated
  using (bucket_id = 'banners');

create policy "banners_insert_own"
  on storage.objects
  for insert
  to authenticated
  with check (
    bucket_id = 'banners'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

create policy "banners_update_own"
  on storage.objects
  for update
  to authenticated
  using (
    bucket_id = 'banners'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  )
  with check (
    bucket_id = 'banners'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

create policy "banners_delete_own"
  on storage.objects
  for delete
  to authenticated
  using (
    bucket_id = 'banners'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );
