-- Krishna Tattoo Studio: Supabase setup (run once in SQL Editor)
-- Uses Supabase Auth + Row Level Security. Never put the service_role/secret key in HTML.

create table if not exists public.admins (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

create table if not exists public.gallery (
  id uuid primary key default gen_random_uuid(),
  title text not null check (char_length(title) between 1 and 80),
  category text not null default 'Custom',
  image_url text not null,
  storage_path text not null,
  created_at timestamptz not null default now()
);

alter table public.admins enable row level security;
alter table public.gallery enable row level security;

revoke all on table public.admins from anon, authenticated;
revoke all on table public.gallery from anon, authenticated;
grant select on table public.admins to authenticated;
grant select on table public.gallery to anon, authenticated;
grant insert, update, delete on table public.gallery to authenticated;

-- Each signed-in admin can see only their own allow-list row.
drop policy if exists "admins read own allowlist row" on public.admins;
create policy "admins read own allowlist row" on public.admins
for select to authenticated using (user_id = (select auth.uid()));

-- Helper checks admin allow-list without recursive RLS queries.
create or replace function public.is_studio_admin()
returns boolean language sql stable security definer set search_path = public
as $$ select exists (select 1 from public.admins where user_id = (select auth.uid())); $$;
revoke all on function public.is_studio_admin() from public;
grant execute on function public.is_studio_admin() to authenticated;

drop policy if exists "public can read gallery" on public.gallery;
create policy "public can read gallery" on public.gallery
for select to anon, authenticated using (true);

drop policy if exists "admins add gallery items" on public.gallery;
create policy "admins add gallery items" on public.gallery
for insert to authenticated with check ((select public.is_studio_admin()));

drop policy if exists "admins edit gallery items" on public.gallery;
create policy "admins edit gallery items" on public.gallery
for update to authenticated using ((select public.is_studio_admin())) with check ((select public.is_studio_admin()));

drop policy if exists "admins delete gallery items" on public.gallery;
create policy "admins delete gallery items" on public.gallery
for delete to authenticated using ((select public.is_studio_admin()));

-- Public read bucket; only allow-listed admins can upload/delete.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('gallery', 'gallery', true, 8388608, array['image/jpeg','image/png','image/webp'])
on conflict (id) do update set public = true, file_size_limit = 8388608,
  allowed_mime_types = array['image/jpeg','image/png','image/webp'];

drop policy if exists "studio admins upload gallery images" on storage.objects;
create policy "studio admins upload gallery images" on storage.objects
for insert to authenticated with check (bucket_id = 'gallery' and (select public.is_studio_admin()));

drop policy if exists "studio admins update gallery images" on storage.objects;
create policy "studio admins update gallery images" on storage.objects
for update to authenticated using (bucket_id = 'gallery' and (select public.is_studio_admin()))
with check (bucket_id = 'gallery' and (select public.is_studio_admin()));

drop policy if exists "studio admins delete gallery images" on storage.objects;
create policy "studio admins delete gallery images" on storage.objects
for delete to authenticated using (bucket_id = 'gallery' and (select public.is_studio_admin()));

-- AFTER creating your admin Auth user, replace the UUID below and run this:
-- insert into public.admins (user_id) values ('YOUR_AUTH_USER_UUID');
