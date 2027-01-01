-- PRATHAM SHADI WALA GHAR: password login + role-based media permissions
-- Run this in Supabase SQL Editor. Phone provider / Twilio is NOT required.
create table if not exists public.app_users (
  id uuid primary key references auth.users(id) on delete cascade,
  username text not null unique check (username ~ '^[a-z0-9._-]{3,30}$'),
  role text not null check (role in ('admin','uploader')),
  created_at timestamptz not null default now()
);

create table if not exists public.media_items (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  mime_type text not null,
  category text not null check (category in ('engagement','haldi','mehndi','sangeet','wedding')),
  storage_path text not null unique,
  public_url text not null,
  uploader_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

alter table public.app_users enable row level security;
alter table public.media_items enable row level security;
create or replace function public.current_app_role()
returns text language sql stable security definer set search_path=public,auth
as $$ select role from public.app_users where id=auth.uid() limit 1; $$;
create or replace function public.is_main_admin()
returns boolean language sql stable security definer set search_path=public,auth
as $$ select coalesce(public.current_app_role()='admin',false); $$;
create or replace function public.can_upload_media()
returns boolean language sql stable security definer set search_path=public,auth
as $$ select coalesce(public.current_app_role() in ('admin','uploader'),false); $$;

drop policy if exists "users can read own access" on public.app_users;
create policy "users can read own access" on public.app_users for select to authenticated using (id=auth.uid() or public.is_main_admin());
drop policy if exists "public can read gallery metadata" on public.media_items;
create policy "public can read gallery metadata" on public.media_items for select to anon,authenticated using (true);
drop policy if exists "only main admin inserts media metadata" on public.media_items;
create policy "authorised users insert own media metadata" on public.media_items for insert to authenticated with check (public.can_upload_media() and uploader_id=auth.uid());
drop policy if exists "only main admin deletes media metadata" on public.media_items;
create policy "admin or owner deletes media metadata" on public.media_items for delete to authenticated using (public.is_main_admin() or uploader_id=auth.uid());

insert into storage.buckets (id,name,public,file_size_limit,allowed_mime_types)
values ('wedding-media','wedding-media',true,52428800,array['image/jpeg','image/png','image/webp','image/heic','video/mp4','video/quicktime','video/webm'])
on conflict (id) do update set public=true;
drop policy if exists "public can view wedding media" on storage.objects;
create policy "public can view wedding media" on storage.objects for select to anon,authenticated using (bucket_id='wedding-media');
drop policy if exists "only main admin uploads wedding media" on storage.objects;
create policy "admin and authorised users upload own folder" on storage.objects for insert to authenticated with check (bucket_id='wedding-media' and public.can_upload_media() and (storage.foldername(name))[1]=auth.uid()::text);
drop policy if exists "only main admin deletes wedding media" on storage.objects;
create policy "admin or uploader deletes own files" on storage.objects for delete to authenticated using (bucket_id='wedding-media' and (public.is_main_admin() or (public.can_upload_media() and (storage.foldername(name))[1]=auth.uid()::text)));

-- Create the first Main Admin user in Supabase Authentication > Users first.
-- Its email must be: chosenusername@login.prathamshadi.local
-- Then run this, replacing the username. The account's UUID is looked up securely.
-- insert into public.app_users(id,username,role)
-- select id,'YOUR_USERNAME','admin' from auth.users where lower(email)=lower('YOUR_USERNAME@login.prathamshadi.local');
