-- SELLORA INITIAL DATABASE SETUP
-- Run this entire file in Supabase > SQL Editor > New query.
-- Creates member profiles, private customer/project records and a private guides bucket.

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  email text,
  package text not null default 'none' check (package in ('none','starter','business','professional','elite')),
  role text not null default 'member' check (role in ('member','admin')),
  membership_status text not null default 'pending' check (membership_status in ('pending','active','suspended')),
  created_at timestamptz not null default now()
);

create table if not exists public.projects (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  business_name text not null,
  business_type text,
  description text,
  created_at timestamptz not null default now()
);

create table if not exists public.clients (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  contact text,
  created_at timestamptz not null default now()
);

create or replace function public.sellora_is_admin()
returns boolean language sql stable security definer set search_path = public
as $$ select exists(select 1 from public.profiles where id = auth.uid() and role = 'admin'); $$;

create or replace function public.sellora_new_profile()
returns trigger language plpgsql security definer set search_path = public
as $$ begin
  insert into public.profiles(id, full_name, email)
  values(new.id, coalesce(new.raw_user_meta_data->>'full_name',''), new.email)
  on conflict (id) do nothing;
  return new;
end; $$;

drop trigger if exists sellora_auth_user_created on auth.users;
create trigger sellora_auth_user_created after insert on auth.users
for each row execute procedure public.sellora_new_profile();

alter table public.profiles enable row level security;
alter table public.projects enable row level security;
alter table public.clients enable row level security;

drop policy if exists "profile read self or admin" on public.profiles;
create policy "profile read self or admin" on public.profiles for select to authenticated
using (id = auth.uid() or public.sellora_is_admin());
drop policy if exists "profile update self basic fields" on public.profiles;
create policy "profile update self basic fields" on public.profiles for update to authenticated
using (id = auth.uid() or public.sellora_is_admin())
with check ((id = auth.uid() and role = 'member' and package = (select p.package from public.profiles p where p.id = auth.uid()) and membership_status = (select p.membership_status from public.profiles p where p.id = auth.uid())) or public.sellora_is_admin());

drop policy if exists "projects owner access" on public.projects;
create policy "projects owner access" on public.projects for all to authenticated
using (user_id = auth.uid() or public.sellora_is_admin())
with check (user_id = auth.uid() or public.sellora_is_admin());
drop policy if exists "clients owner access" on public.clients;
create policy "clients owner access" on public.clients for all to authenticated
using (user_id = auth.uid() or public.sellora_is_admin())
with check (user_id = auth.uid() or public.sellora_is_admin());

insert into storage.buckets (id, name, public) values ('sellora-guides','sellora-guides',false)
on conflict (id) do update set public = false;

drop policy if exists "members read guides in their package" on storage.objects;
create policy "members read guides in their package" on storage.objects for select to authenticated
using (bucket_id = 'sellora-guides' and exists (
  select 1 from public.profiles p where p.id = auth.uid() and p.membership_status = 'active' and (
    (storage.foldername(name))[1] = 'guide-1' or
    (p.package in ('business','professional','elite') and (storage.foldername(name))[1] = 'guide-2') or
    (p.package in ('professional','elite') and (storage.foldername(name))[1] = 'guide-3') or
    (p.package = 'elite' and (storage.foldername(name))[1] = 'guide-4')
  )
));

-- After creating your own account, promote YOUR account to admin by replacing the email below
-- and running this statement separately. Do not promote member accounts.
-- update public.profiles set role='admin', membership_status='active', package='elite'
-- where email='YOUR-SELLORA-OWNER-EMAIL';
