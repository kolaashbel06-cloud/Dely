-- =====================================================================
-- DELY — base de données Supabase
-- À coller dans Supabase > SQL Editor > New query > Run
-- Conseil : utilise un NOUVEAU projet Supabase (propre) pour Dely.
-- =====================================================================

-- ---------- Tables ----------
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  username text unique,
  avatar_url text,
  bio text default '',
  last_display_name_change timestamptz,
  last_username_change timestamptz,
  created_at timestamptz default now()
);

create table if not exists public.videos (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  video_url text not null,
  caption text default '',
  music_name text default 'Son original',
  likes_count integer not null default 0,
  created_at timestamptz default now()
);

create table if not exists public.likes (
  user_id uuid references public.profiles(id) on delete cascade,
  video_id uuid references public.videos(id) on delete cascade,
  created_at timestamptz default now(),
  primary key (user_id, video_id)
);

-- ---------- Compteur de likes automatique ----------
create or replace function public.update_likes_count()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if tg_op = 'INSERT' then
    update public.videos set likes_count = likes_count + 1 where id = new.video_id;
  elsif tg_op = 'DELETE' then
    update public.videos set likes_count = greatest(likes_count - 1, 0) where id = old.video_id;
  end if;
  return null;
end; $$;

drop trigger if exists likes_count_trigger on public.likes;
create trigger likes_count_trigger
after insert or delete on public.likes
for each row execute function public.update_likes_count();

-- ---------- Profil créé automatiquement à l'inscription ----------
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public as $$
declare base text;
begin
  base := lower(regexp_replace(split_part(coalesce(new.email, 'user'), '@', 1), '[^a-zA-Z0-9_.]', '', 'g'));
  if length(base) < 3 then base := 'user'; end if;
  insert into public.profiles (id, display_name, username)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'full_name', split_part(coalesce(new.email, 'user'), '@', 1)),
    left(base, 18) || '_' || substr(replace(new.id::text, '-', ''), 1, 4)
  )
  on conflict (id) do nothing;
  return new;
end; $$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute function public.handle_new_user();

-- ---------- Sécurité (RLS) ----------
alter table public.profiles enable row level security;
alter table public.videos   enable row level security;
alter table public.likes    enable row level security;

drop policy if exists "profiles_select" on public.profiles;
drop policy if exists "profiles_insert" on public.profiles;
drop policy if exists "profiles_update" on public.profiles;
create policy "profiles_select" on public.profiles for select using (true);
create policy "profiles_insert" on public.profiles for insert with check (auth.uid() = id);
create policy "profiles_update" on public.profiles for update using (auth.uid() = id);

drop policy if exists "videos_select" on public.videos;
drop policy if exists "videos_insert" on public.videos;
drop policy if exists "videos_delete" on public.videos;
create policy "videos_select" on public.videos for select using (true);
create policy "videos_insert" on public.videos for insert with check (auth.uid() = user_id);
create policy "videos_delete" on public.videos for delete using (auth.uid() = user_id);

drop policy if exists "likes_select" on public.likes;
drop policy if exists "likes_insert" on public.likes;
drop policy if exists "likes_delete" on public.likes;
create policy "likes_select" on public.likes for select using (auth.uid() = user_id);
create policy "likes_insert" on public.likes for insert with check (auth.uid() = user_id);
create policy "likes_delete" on public.likes for delete using (auth.uid() = user_id);

-- ---------- Profils des comptes déjà existants ----------
insert into public.profiles (id, display_name, username)
select u.id,
       split_part(coalesce(u.email, 'user'), '@', 1),
       left(lower(regexp_replace(split_part(coalesce(u.email, 'user'), '@', 1), '[^a-zA-Z0-9_.]', '', 'g')), 18)
         || '_' || substr(replace(u.id::text, '-', ''), 1, 4)
from auth.users u
on conflict (id) do nothing;

-- ---------- 3 vidéos de TEST (à supprimer plus tard) ----------
-- Après t'être inscrit une première fois dans l'appli, exécute ceci :
-- insert into public.videos (user_id, video_url, caption, music_name)
-- select id, v.url, v.caption, 'Son original'
-- from (select id from public.profiles limit 1) p,
-- (values
--   ('https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4', 'Vidéo de test numéro 1'),
--   ('https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerEscapes.mp4', 'Vidéo de test numéro 2'),
--   ('https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerFun.mp4', 'Vidéo de test numéro 3')
-- ) as v(url, caption);
