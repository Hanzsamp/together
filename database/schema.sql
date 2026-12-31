-- TWOGETHER database schema (Supabase PostgreSQL)
create extension if not exists pgcrypto;
create table if not exists public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 display_name text,
 avatar_url text,
 created_at timestamptz not null default now()
);
create table if not exists public.couple_spaces (
 id uuid primary key default gen_random_uuid(),
 name text not null default 'Our Space',
 owner_id uuid not null references auth.users(id) on delete cascade,
 created_at timestamptz not null default now()
);
create table if not exists public.couple_members (
 space_id uuid not null references public.couple_spaces(id) on delete cascade,
 user_id uuid not null references auth.users(id) on delete cascade,
 role text not null default 'member' check (role in ('owner','member')),
 joined_at timestamptz not null default now(),
 primary key(space_id,user_id),
 unique(user_id)
);
create table if not exists public.invitations (
 id uuid primary key default gen_random_uuid(),
 space_id uuid not null references public.couple_spaces(id) on delete cascade,
 code_hash text not null unique,
 created_by uuid not null references auth.users(id) on delete cascade,
 expires_at timestamptz not null,
 used_at timestamptz,
 created_at timestamptz not null default now()
);
create table if not exists public.memories (
 id uuid primary key default gen_random_uuid(),
 space_id uuid not null references public.couple_spaces(id) on delete cascade,
 uploaded_by uuid not null references auth.users(id) on delete cascade,
 title text not null default '',
 file_path text not null,
 media_type text not null default 'image',
 is_favorite boolean not null default false,
 captured_at date,
 created_at timestamptz not null default now()
);
create table if not exists public.letters (
 id uuid primary key default gen_random_uuid(),
 space_id uuid not null references public.couple_spaces(id) on delete cascade,
 author_id uuid not null references auth.users(id) on delete cascade,
 title text not null,
 body text not null,
 created_at timestamptz not null default now()
);
create table if not exists public.special_dates (
 id uuid primary key default gen_random_uuid(),
 space_id uuid not null references public.couple_spaces(id) on delete cascade,
 title text not null,
 event_date date not null,
 created_by uuid not null references auth.users(id) on delete cascade,
 created_at timestamptz not null default now()
);
create table if not exists public.surprises (
 id uuid primary key default gen_random_uuid(),
 space_id uuid not null references public.couple_spaces(id) on delete cascade,
 created_by uuid not null references auth.users(id) on delete cascade,
 title text not null,
 body text not null,
 reveal_at timestamptz,
 created_at timestamptz not null default now()
);
create or replace function public.is_space_member(target_space uuid)
returns boolean language sql stable security definer set search_path=public
as $$ select exists(select 1 from public.couple_members where space_id=target_space and user_id=auth.uid()); $$;
alter table public.profiles enable row level security;
alter table public.couple_spaces enable row level security;
alter table public.couple_members enable row level security;
alter table public.invitations enable row level security;
alter table public.memories enable row level security;
alter table public.letters enable row level security;
alter table public.special_dates enable row level security;
alter table public.surprises enable row level security;
create policy "profile own read" on public.profiles for select using(id=auth.uid());
create policy "profile own insert" on public.profiles for insert with check(id=auth.uid());
create policy "profile own update" on public.profiles for update using(id=auth.uid()) with check(id=auth.uid());
create policy "members read own space" on public.couple_members for select using(user_id=auth.uid() or public.is_space_member(space_id));
create policy "spaces members read" on public.couple_spaces for select using(public.is_space_member(id));
create policy "spaces owner create" on public.couple_spaces for insert with check(owner_id=auth.uid());
create policy "spaces owner update" on public.couple_spaces for update using(owner_id=auth.uid()) with check(owner_id=auth.uid());
create policy "members owner add" on public.couple_members for insert with check(user_id=auth.uid() or exists(select 1 from public.couple_spaces s where s.id=space_id and s.owner_id=auth.uid()));
create policy "members self leave" on public.couple_members for delete using(user_id=auth.uid());
create policy "invitation member read" on public.invitations for select using(public.is_space_member(space_id));
create policy "invitation owner create" on public.invitations for insert with check(created_by=auth.uid() and exists(select 1 from public.couple_spaces s where s.id=space_id and s.owner_id=auth.uid()));
create policy "memory member read" on public.memories for select using(public.is_space_member(space_id));
create policy "memory member add" on public.memories for insert with check(uploaded_by=auth.uid() and public.is_space_member(space_id));
create policy "memory member update" on public.memories for update using(public.is_space_member(space_id)) with check(public.is_space_member(space_id));
create policy "memory uploader delete" on public.memories for delete using(uploaded_by=auth.uid());
create policy "letters member access" on public.letters for all using(public.is_space_member(space_id)) with check(public.is_space_member(space_id) and author_id=auth.uid());
create policy "dates member access" on public.special_dates for all using(public.is_space_member(space_id)) with check(public.is_space_member(space_id) and created_by=auth.uid());
create policy "surprises member access" on public.surprises for all using(public.is_space_member(space_id)) with check(public.is_space_member(space_id) and created_by=auth.uid());
-- Storage bucket: create private bucket named 'couple-media' in Supabase Storage UI.
-- Add storage policies separately after the bucket is created; do not make it public.
