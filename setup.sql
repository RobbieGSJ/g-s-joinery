-- G&S Joinery Timesheets — database setup
-- Paste this whole file into Supabase → SQL Editor → New query, then press Run.
-- It's safe to run more than once.
--
-- If you change the two login emails, change them here AND in config.js.

-- 1. Who counts as staff / boss ------------------------------------------
create or replace function public.gs_email() returns text
language sql stable as $$ select lower(coalesce(auth.jwt() ->> 'email', '')) $$;

create or replace function public.gs_is_boss() returns boolean
language sql stable as $$ select public.gs_email() = 'boss@gsjoinery.app' $$;

create or replace function public.gs_is_member() returns boolean
language sql stable as $$ select public.gs_email() in ('boss@gsjoinery.app', 'staff@gsjoinery.app') $$;

-- 2. Tables ---------------------------------------------------------------
create table if not exists public.staff (
  id         uuid primary key default gen_random_uuid(),
  name       text not null check (length(trim(name)) > 0),
  trade      text not null default '',
  active     boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.entries (
  id          uuid primary key default gen_random_uuid(),
  staff_id    uuid not null references public.staff(id) on delete cascade,
  date        date not null,
  start_time  text not null check (start_time ~ '^\d{2}:\d{2}'),
  finish_time text not null check (finish_time ~ '^\d{2}:\d{2}'),
  break_mins  int  not null default 0 check (break_mins between 0 and 600),
  job         text not null default '',
  notes       text not null default '',
  updated_at  timestamptz not null default now()
);
create index if not exists entries_date_idx on public.entries(date);

create table if not exists public.weeks (
  staff_id   uuid not null references public.staff(id) on delete cascade,
  week_start date not null,
  status     text not null default 'draft' check (status in ('draft','submitted','approved')),
  updated_at timestamptz not null default now(),
  primary key (staff_id, week_start)
);

create table if not exists public.settings (
  key   text primary key,
  value text
);

-- 2b. Version 2 additions: holiday/sick/college days and holiday allowance.
--     (Adds columns to an existing database; does nothing if already there.)
alter table public.entries add column if not exists kind  text not null default 'work';
alter table public.entries add column if not exists hours numeric;
alter table public.entries alter column start_time  drop not null;
alter table public.entries alter column finish_time drop not null;
alter table public.staff   add column if not exists holiday_days numeric not null default 28;
do $$ begin
  alter table public.entries add constraint entries_kind_chk check (kind in ('work','college','holiday','sick'));
exception when duplicate_object then null; end $$;
do $$ begin
  alter table public.entries add constraint entries_shape_chk check (
    (kind = 'work' and start_time is not null and finish_time is not null)
    or (kind <> 'work' and hours is not null and hours > 0 and hours <= 24));
exception when duplicate_object then null; end $$;
create index if not exists entries_kind_date_idx on public.entries(kind, date);

-- A week is open for staff to edit until it's submitted.
create or replace function public.gs_week_open(sid uuid, d date) returns boolean
language sql stable security definer set search_path = public as $$
  select not exists (
    select 1 from public.weeks w
    where w.staff_id = sid
      and w.week_start = date_trunc('week', d)::date
      and w.status <> 'draft')
$$;

-- 3. Security rules -------------------------------------------------------
alter table public.staff    enable row level security;
alter table public.entries  enable row level security;
alter table public.weeks    enable row level security;
alter table public.settings enable row level security;

revoke all on public.staff, public.entries, public.weeks, public.settings from anon;
grant select, insert, update, delete on public.staff, public.entries, public.weeks, public.settings to authenticated;

drop policy if exists gs_read on public.staff;
drop policy if exists gs_boss on public.staff;
create policy gs_read on public.staff for select to authenticated using (public.gs_is_member());
create policy gs_boss on public.staff for all    to authenticated using (public.gs_is_boss()) with check (public.gs_is_boss());

-- Staff can add/edit/delete hours only while that week is still a draft. Boss can always.
drop policy if exists gs_read   on public.entries;
drop policy if exists gs_insert on public.entries;
drop policy if exists gs_update on public.entries;
drop policy if exists gs_delete on public.entries;
create policy gs_read   on public.entries for select to authenticated using (public.gs_is_member());
create policy gs_insert on public.entries for insert to authenticated
  with check (public.gs_is_boss() or (public.gs_is_member() and public.gs_week_open(staff_id, date)));
create policy gs_update on public.entries for update to authenticated
  using      (public.gs_is_boss() or (public.gs_is_member() and public.gs_week_open(staff_id, date)))
  with check (public.gs_is_boss() or (public.gs_is_member() and public.gs_week_open(staff_id, date)));
create policy gs_delete on public.entries for delete to authenticated
  using (public.gs_is_boss() or (public.gs_is_member() and public.gs_week_open(staff_id, date)));

-- Staff can only submit a draft week. Only the boss can approve or reopen.
drop policy if exists gs_read   on public.weeks;
drop policy if exists gs_insert on public.weeks;
drop policy if exists gs_update on public.weeks;
create policy gs_read   on public.weeks for select to authenticated using (public.gs_is_member());
create policy gs_insert on public.weeks for insert to authenticated
  with check (public.gs_is_boss() or (public.gs_is_member() and status = 'submitted'));
create policy gs_update on public.weeks for update to authenticated
  using      (public.gs_is_boss() or (public.gs_is_member() and status = 'draft'))
  with check (public.gs_is_boss() or (public.gs_is_member() and status = 'submitted'));

drop policy if exists gs_read on public.settings;
drop policy if exists gs_boss on public.settings;
create policy gs_read on public.settings for select to authenticated using (public.gs_is_member());
create policy gs_boss on public.settings for all    to authenticated using (public.gs_is_boss()) with check (public.gs_is_boss());

-- 4. Keep updated_at current ----------------------------------------------
create or replace function public.gs_touch() returns trigger language plpgsql as $$
begin new.updated_at = now(); return new; end $$;
drop trigger if exists gs_touch_entries on public.entries;
create trigger gs_touch_entries before update on public.entries for each row execute function public.gs_touch();
drop trigger if exists gs_touch_weeks on public.weeks;
create trigger gs_touch_weeks before update on public.weeks for each row execute function public.gs_touch();
