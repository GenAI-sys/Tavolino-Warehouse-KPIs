-- Tavolino Warehouse KPIs: Supabase setup
-- Run this once in Supabase > SQL Editor.
-- BEFORE running: replace REPLACE_WITH_YOUR_DEVICE_KEY with a long random code
-- (20+ letters/numbers). Put the SAME code in config.js as deviceKey.

create table if not exists public.records (
  id         text primary key,
  user_id    text,
  user_name  text not null,
  date       date not null,
  task       text not null,
  pick       text not null default '',
  start_at   timestamptz not null,
  end_at     timestamptz,
  note       text not null default '',
  synced_at  timestamptz not null default now()
);
create index if not exists records_date_idx on public.records (date);
create index if not exists records_user_idx on public.records (user_name);

create table if not exists public.settings (
  key   text primary key,
  value text not null
);

insert into public.settings (key, value)
values ('device_key', 'REPLACE_WITH_YOUR_DEVICE_KEY')
on conflict (key) do update set value = excluded.value;

-- Lock the tables: nobody can read or write them directly except a signed-in manager (read only).
alter table public.records  enable row level security;
alter table public.settings enable row level security;

drop policy if exists "managers read records" on public.records;
create policy "managers read records" on public.records
  for select to authenticated using (true);
-- (no policies on settings = nobody can read it through the API)

-- Phones send data through this one function, which checks the device key.
create or replace function public.sync_records(p_key text, p_records jsonb)
returns integer
language plpgsql
security definer
set search_path = public
as $$
declare n integer;
begin
  if p_key is null or not exists (
    select 1 from public.settings where key = 'device_key' and value = p_key
  ) then
    raise exception 'invalid device key' using errcode = '28000';
  end if;

  insert into public.records (id, user_id, user_name, date, task, pick, start_at, end_at, note)
  select x.id, x.user_id, x.user_name, x.date, x.task, coalesce(x.pick, ''), x.start_at, x.end_at, coalesce(x.note, '')
  from jsonb_to_recordset(p_records) as x(
    id text, user_id text, user_name text, date date, task text, pick text,
    start_at timestamptz, end_at timestamptz, note text)
  on conflict (id) do update
    set end_at = excluded.end_at, note = excluded.note, synced_at = now();

  get diagnostics n = row_count;
  return n;
end;
$$;

revoke all on function public.sync_records(text, jsonb) from public;
grant execute on function public.sync_records(text, jsonb) to anon, authenticated;
