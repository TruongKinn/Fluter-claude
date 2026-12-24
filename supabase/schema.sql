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
