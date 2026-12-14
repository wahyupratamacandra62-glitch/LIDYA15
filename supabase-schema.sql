-- LIDYA 15 Supabase schema (run in SQL Editor)
create type public.app_role as enum ('user','admin');
create type public.request_status as enum ('Pending','Dicek','Diterima','Ditolak');
create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default 'Pengguna',
  role public.app_role not null default 'user',
  created_at timestamptz not null default now()
);
create table public.service_requests (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  service text not null,
  details text not null check (char_length(details) between 10 and 500),
  contact text not null,
  amount integer not null check (amount >= 0),
  status public.request_status not null default 'Pending',
  created_at timestamptz not null default now()
);
create table public.wallet_transactions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  amount integer not null,
  kind text not null check (kind in ('credit','withdrawal')),
  status public.request_status not null default 'Pending',
  created_at timestamptz not null default now()
);
create table public.app_settings (
  key text primary key,
  value jsonb not null,
  updated_at timestamptz not null default now()
);
alter table public.profiles enable row level security;
alter table public.service_requests enable row level security;
alter table public.wallet_transactions enable row level security;
alter table public.app_settings enable row level security;

create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path = public
as $$ select exists(select 1 from public.profiles where id = auth.uid() and role = 'admin'); $$;

create policy "read own profile or admin" on public.profiles for select
using (id = auth.uid() or public.is_admin());
create policy "update own profile name" on public.profiles for update
using (id = auth.uid()) with check (id = auth.uid() and role = (select p.role from public.profiles p where p.id = auth.uid()));
create policy "read own requests or admin" on public.service_requests for select
using (user_id = auth.uid() or public.is_admin());
create policy "create own requests" on public.service_requests for insert
with check (user_id = auth.uid());
create policy "admin update requests" on public.service_requests for update
using (public.is_admin()) with check (public.is_admin());
create policy "read own wallet or admin" on public.wallet_transactions for select
using (user_id = auth.uid() or public.is_admin());
create policy "admin manage wallet" on public.wallet_transactions for all
using (public.is_admin()) with check (public.is_admin());
create policy "read settings" on public.app_settings for select using (true);
create policy "admin manage settings" on public.app_settings for all
using (public.is_admin()) with check (public.is_admin());

-- Create a profile after signup. Role is always user; promote trusted admins manually.
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public
as $$ begin
  insert into public.profiles(id, display_name, role)
  values(new.id, coalesce(new.raw_user_meta_data->>'display_name','Pengguna'), 'user');
  return new;
end; $$;
create trigger on_auth_user_created after insert on auth.users
for each row execute procedure public.handle_new_user();

-- IMPORTANT: promote an administrator manually after verifying their identity:
-- update public.profiles set role='admin' where id='AUTH_USER_UUID';
