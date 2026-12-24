-- Run once in the Supabase SQL editor.
create table if not exists public.profile (
  id uuid primary key references auth.users (id) on delete cascade,
  email text,
  name text,
  job text,
  avatar text,
  diamond integer,
  expiry_date_premium timestamptz,
  is_lifetime_premium boolean,
  updated_at timestamptz
);

alter table public.profile enable row level security;

create policy "read own profile" on public.profile
  for select using (auth.uid() = id);

-- Users may write their profile but not the premium columns.
revoke insert, update on public.profile from anon, authenticated;
grant insert (id, email, name, job, avatar, diamond, updated_at),
      update (id, email, name, job, avatar, diamond, updated_at)
  on public.profile to authenticated;

create policy "insert own profile" on public.profile
  for insert with check (auth.uid() = id);

create policy "update own profile" on public.profile
  for update using (auth.uid() = id) with check (auth.uid() = id);

create table if not exists public.user_data (
  user_id uuid not null references auth.users (id) on delete cascade,
  key text not null,
  value jsonb not null,
  updated_at timestamptz not null default now(),
  primary key (user_id, key)
);

alter table public.user_data enable row level security;
revoke all on public.user_data from anon, authenticated;
grant select, insert, update, delete on public.user_data to authenticated;

create policy "own data" on public.user_data for all to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id);
