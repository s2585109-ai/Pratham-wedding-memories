-- PRATHAM SHADI WALA GHAR: run this in Supabase SQL Editor
-- Create a PUBLIC bucket so visitors can view/download files without signing in.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('wedding-gallery','wedding-gallery',true,524288000, array['image/jpeg','image/png','image/webp','image/gif','image/heic','video/mp4','video/webm','video/quicktime'])
on conflict (id) do update set public=true, file_size_limit=524288000;

create table if not exists public.gallery_files (
 id uuid primary key default gen_random_uuid(),
 name text not null,
 category text not null check (category in ('wedding','haldi','mehndi','sangeet')),
 storage_path text not null unique,
 mime_type text not null,
 uploaded_by uuid not null references auth.users(id),
 created_at timestamptz not null default now()
);
alter table public.gallery_files enable row level security;
drop policy if exists "Public can view gallery metadata" on public.gallery_files;
create policy "Public can view gallery metadata" on public.gallery_files for select using (true);
drop policy if exists "Authenticated users can upload gallery metadata" on public.gallery_files;
create policy "Authenticated users can upload gallery metadata" on public.gallery_files for insert to authenticated with check (uploaded_by = auth.uid());

drop policy if exists "Public can view wedding gallery files" on storage.objects;
create policy "Public can view wedding gallery files" on storage.objects for select using (bucket_id = 'wedding-gallery');
drop policy if exists "Authenticated users can upload wedding gallery files" on storage.objects;
create policy "Authenticated users can upload wedding gallery files" on storage.objects for insert to authenticated with check (bucket_id = 'wedding-gallery');
