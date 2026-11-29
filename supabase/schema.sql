-- =====================================================================
-- Ideen-Arena: Datenbank für Supabase
-- Einmal komplett im Supabase SQL-Editor ausführen (Projekt → SQL Editor → New query).
-- Danach dich selbst als Moderator eintragen (ganz unten).
-- =====================================================================

create extension if not exists pgcrypto;

-- Laufende Woche, ISO-Format wie in der App (z. B. 2026-W48), Wechsel Montag 00:00 deutscher Zeit
create or replace function public.current_week() returns text
language sql stable as $$
  select to_char(now() at time zone 'Europe/Berlin', 'IYYY-"W"IW')
$$;

-- ---------- Moderatoren ----------
create table if not exists public.admins (
  user_id uuid primary key references auth.users(id) on delete cascade
);
alter table public.admins enable row level security;
drop policy if exists "eigenen Eintrag sehen" on public.admins;
create policy "eigenen Eintrag sehen" on public.admins for select using (user_id = auth.uid());

create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.admins where user_id = auth.uid())
$$;

-- ---------- Ideen ----------
create table if not exists public.projects (
  id         uuid primary key default gen_random_uuid(),
  owner      uuid not null default auth.uid() references auth.users(id) on delete cascade,
  author     text not null check (char_length(author) between 1 and 30),
  week       text not null default public.current_week(),
  cat        text not null check (cat in ('ki','buch','werk','sonst')),
  ki         text not null check (ki in ('ki','mix','noki')),
  title      text not null check (char_length(title) between 1 and 60),
  tagline    text not null check (char_length(tagline) between 1 and 120),
  descr      text not null check (char_length(descr) between 1 and 2000),
  links      text not null default '' check (char_length(links) <= 200),
  images     text[] not null default '{}' check (cardinality(images) <= 4),
  hidden     boolean not null default false,   -- ausgeblendet (gemeldet oder von Moderation)
  approved   boolean not null default false,   -- von Moderation freigegeben: wird nicht mehr automatisch ausgeblendet
  created_at timestamptz not null default now()
);
alter table public.projects enable row level security;

drop policy if exists "Ideen lesen" on public.projects;
create policy "Ideen lesen" on public.projects for select
  using (not hidden or owner = auth.uid() or public.is_admin());

drop policy if exists "Idee einreichen" on public.projects;
create policy "Idee einreichen" on public.projects for insert to authenticated
  with check (owner = auth.uid() and week = public.current_week() and not hidden and not approved);

drop policy if exists "Idee löschen" on public.projects;
create policy "Idee löschen" on public.projects for delete to authenticated
  using (owner = auth.uid() or public.is_admin());

drop policy if exists "Moderation ändert Ideen" on public.projects;
create policy "Moderation ändert Ideen" on public.projects for update to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- ---------- Stimmen ----------
create table if not exists public.votes (
  project_id uuid not null references public.projects(id) on delete cascade,
  user_id    uuid not null default auth.uid() references auth.users(id) on delete cascade,
  type       text not null check (type in ('l','d','f')),   -- Like, Dislike, Flexlike
  week       text not null,
  created_at timestamptz not null default now(),
  primary key (project_id, user_id)                          -- eine Stimme pro Person und Idee
);
alter table public.votes enable row level security;

drop policy if exists "Stimmen lesen" on public.votes;
create policy "Stimmen lesen" on public.votes for select using (true);

drop policy if exists "abstimmen" on public.votes;
create policy "abstimmen" on public.votes for insert to authenticated
  with check (
    user_id = auth.uid()
    and exists (
      select 1 from public.projects p
      where p.id = project_id
        and p.week = votes.week
        and p.week = public.current_week()   -- nur in der laufenden Woche
        and p.owner <> auth.uid()            -- keine Stimme für eigene Ideen
        and not p.hidden
    )
  );

-- höchstens 3 Flexlikes pro Person und Woche
create or replace function public.check_flex() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if new.type = 'f' and (select count(*) from public.votes
       where user_id = new.user_id and week = new.week and type = 'f') >= 3 then
    raise exception 'Keine Flexlikes mehr diese Woche';
  end if;
  return new;
end $$;
drop trigger if exists check_flex on public.votes;
create trigger check_flex before insert on public.votes for each row execute function public.check_flex();

-- ---------- Kommentare ----------
create table if not exists public.comments (
  id         uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects(id) on delete cascade,
  user_id    uuid not null default auth.uid() references auth.users(id) on delete cascade,
  name       text not null check (char_length(name) between 1 and 30),
  body       text not null check (char_length(body) between 1 and 500),
  created_at timestamptz not null default now()
);
alter table public.comments enable row level security;

drop policy if exists "Kommentare lesen" on public.comments;
create policy "Kommentare lesen" on public.comments for select
  using (exists (select 1 from public.projects p where p.id = project_id));

drop policy if exists "kommentieren" on public.comments;
create policy "kommentieren" on public.comments for insert to authenticated
  with check (user_id = auth.uid() and exists (select 1 from public.projects p where p.id = project_id and not p.hidden));

drop policy if exists "Kommentar löschen" on public.comments;
create policy "Kommentar löschen" on public.comments for delete to authenticated
  using (user_id = auth.uid() or public.is_admin());

-- ---------- Meldungen ----------
create table if not exists public.reports (
  id         uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects(id) on delete cascade,
  user_id    uuid not null default auth.uid() references auth.users(id) on delete cascade,
  reason     text not null check (char_length(reason) between 1 and 60),
  created_at timestamptz not null default now(),
  unique (project_id, user_id)                               -- jede Person meldet eine Idee nur einmal
);
alter table public.reports enable row level security;

drop policy if exists "melden" on public.reports;
create policy "melden" on public.reports for insert to authenticated
  with check (user_id = auth.uid() and exists (select 1 from public.projects p where p.id = project_id and p.owner <> auth.uid()));

drop policy if exists "Moderation liest Meldungen" on public.reports;
create policy "Moderation liest Meldungen" on public.reports for select using (public.is_admin());

-- ab 3 Meldungen automatisch ausblenden, außer die Moderation hat die Idee freigegeben
create or replace function public.auto_hide() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  update public.projects set hidden = true
   where id = new.project_id and not approved
     and (select count(*) from public.reports where project_id = new.project_id) >= 3;
  return new;
end $$;
drop trigger if exists auto_hide on public.reports;
create trigger auto_hide after insert on public.reports for each row execute function public.auto_hide();

-- ---------- Bilder (Storage) ----------
insert into storage.buckets (id, name, public) values ('bilder', 'bilder', true)
  on conflict (id) do nothing;

drop policy if exists "Bilder hochladen" on storage.objects;
create policy "Bilder hochladen" on storage.objects for insert to authenticated
  with check (bucket_id = 'bilder' and (storage.foldername(name))[1] = auth.uid()::text);

drop policy if exists "eigene Bilder löschen" on storage.objects;
create policy "eigene Bilder löschen" on storage.objects for delete to authenticated
  using (bucket_id = 'bilder' and (storage.foldername(name))[1] = auth.uid()::text);

-- ---------- Live-Aktualisierung ----------
do $$ begin
  alter publication supabase_realtime add table public.projects, public.votes, public.comments;
exception when duplicate_object then null; end $$;

-- =====================================================================
-- ZUM SCHLUSS: Dich als Moderator eintragen.
-- Erst einmal in der App anmelden (Link per E-Mail), dann diese Zeile
-- mit deiner E-Mail-Adresse ausführen:
--
-- insert into public.admins (user_id) select id from auth.users where email = 'deine@email.de';
-- =====================================================================
