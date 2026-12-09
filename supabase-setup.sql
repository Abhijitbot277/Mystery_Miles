-- Roamly / Mystery Miles database setup
-- Run this whole script in Supabase SQL Editor.
-- Replace admin@example.com with the email address you will use for the admin login.

create table if not exists public.registrations (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(trim(name)) between 1 and 50),
  age integer not null check (age between 18 and 100),
  starting_group text not null check (starting_group in ('Solo','Couple','Friends')),
  people_range text not null check (people_range in ('0','1–3','4–6','7–10')),
  traits text[] not null default '{}',
  group_energy text not null check (group_energy in ('Calm','Balanced','High-energy')),
  created_at timestamptz not null default now()
);

create table if not exists public.admin_users (
  email text primary key
);

alter table public.registrations enable row level security;
alter table public.admin_users enable row level security;

drop policy if exists "Anyone can submit a registration" on public.registrations;
create policy "Anyone can submit a registration"
on public.registrations for insert to anon, authenticated
with check (
  char_length(trim(name)) between 1 and 50
  and age between 18 and 100
  and starting_group in ('Solo','Couple','Friends')
  and people_range in ('0','1–3','4–6','7–10')
  and group_energy in ('Calm','Balanced','High-energy')
);

drop policy if exists "Allowlisted admins can read registrations" on public.registrations;
create policy "Allowlisted admins can read registrations"
on public.registrations for select to authenticated
using (
  exists (
    select 1 from public.admin_users
    where lower(admin_users.email) = lower(auth.jwt() ->> 'email')
  )
);

drop policy if exists "Admins can verify their own allowlist entry" on public.admin_users;
create policy "Admins can verify their own allowlist entry"
on public.admin_users for select to authenticated
using (lower(email) = lower(auth.jwt() ->> 'email'));

-- IMPORTANT: replace this with your own email before running:
insert into public.admin_users(email) values ('admin@example.com')
on conflict (email) do nothing;

grant insert on public.registrations to anon, authenticated;
grant select on public.registrations to authenticated;
grant select on public.admin_users to authenticated;
