-- Rosterly leave-management foundation for Supabase.
-- Apply in Supabase SQL Editor after creating Auth users.
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  role text not null default 'employee' check (role in ('operations_admin','employee')),
  employee_id text unique,
  created_at timestamptz not null default now()
);

create table if not exists public.leave_types (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  description text,
  is_paid boolean not null default true,
  active boolean not null default true
);

create table if not exists public.leave_balances (
  id uuid primary key default gen_random_uuid(),
  employee_id text not null,
  leave_type_id uuid not null references public.leave_types(id),
  entitlement numeric(6,2) not null default 0 check (entitlement >= 0),
  used numeric(6,2) not null default 0 check (used >= 0),
  year integer not null default extract(year from now()),
  unique(employee_id, leave_type_id, year)
);

create table if not exists public.leave_requests (
  id uuid primary key default gen_random_uuid(),
  employee_id text not null,
  leave_type_id uuid not null references public.leave_types(id),
  start_date date not null,
  end_date date not null,
  duration text not null default 'full_day' check (duration in ('full_day','first_half','second_half')),
  reason text not null,
  status text not null default 'pending' check (status in ('pending','approved','rejected','cancelled')),
  reviewer_id uuid references public.profiles(id),
  reviewer_comment text,
  submitted_at timestamptz not null default now(),
  reviewed_at timestamptz,
  constraint valid_leave_dates check (end_date >= start_date)
);

create table if not exists public.leave_audit_logs (
  id uuid primary key default gen_random_uuid(),
  request_id uuid not null references public.leave_requests(id) on delete cascade,
  actor_id uuid references public.profiles(id),
  action text not null,
  details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table if not exists public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  title text not null,
  body text not null,
  read_at timestamptz,
  created_at timestamptz not null default now()
);

insert into public.leave_types(name,description) values
 ('Annual Leave','Planned paid time off'),
 ('Sick Leave','Time off for illness'),
 ('Casual Leave','Short personal time off'),
 ('Other Leave','Other approved absence')
on conflict(name) do nothing;

alter table public.profiles enable row level security;
alter table public.leave_types enable row level security;
alter table public.leave_balances enable row level security;
alter table public.leave_requests enable row level security;
alter table public.leave_audit_logs enable row level security;
alter table public.notifications enable row level security;

create or replace function public.is_operations_admin()
returns boolean language sql stable security definer set search_path = public
as $$ select exists(select 1 from public.profiles p where p.id = auth.uid() and p.role = 'operations_admin') $$;

-- Profiles: users can read their own profile; operations admins can read workspace profiles.
drop policy if exists "profiles_read_self_or_admin" on public.profiles;
create policy "profiles_read_self_or_admin" on public.profiles for select to authenticated
using (id = auth.uid() or public.is_operations_admin());

-- Leave types are readable by signed-in users; only operations admins manage them.
drop policy if exists "leave_types_read" on public.leave_types;
create policy "leave_types_read" on public.leave_types for select to authenticated using (active = true or public.is_operations_admin());
drop policy if exists "leave_types_admin_manage" on public.leave_types;
create policy "leave_types_admin_manage" on public.leave_types for all to authenticated using (public.is_operations_admin()) with check (public.is_operations_admin());

-- Employee_id is resolved through the signed-in user's profile; no self-approval.
drop policy if exists "leave_requests_read_own_or_admin" on public.leave_requests;
create policy "leave_requests_read_own_or_admin" on public.leave_requests for select to authenticated
using (employee_id = (select employee_id from public.profiles where id = auth.uid()) or public.is_operations_admin());
drop policy if exists "leave_requests_employee_submit" on public.leave_requests;
create policy "leave_requests_employee_submit" on public.leave_requests for insert to authenticated
with check (employee_id = (select employee_id from public.profiles where id = auth.uid()) and status = 'pending' and reviewer_id is null);
drop policy if exists "leave_requests_admin_review" on public.leave_requests;
create policy "leave_requests_admin_review" on public.leave_requests for update to authenticated
using (public.is_operations_admin()) with check (public.is_operations_admin());

-- Balances and audit details are private to the employee and operations admins.
drop policy if exists "leave_balances_read_own_or_admin" on public.leave_balances;
create policy "leave_balances_read_own_or_admin" on public.leave_balances for select to authenticated
using (employee_id = (select employee_id from public.profiles where id = auth.uid()) or public.is_operations_admin());
drop policy if exists "leave_balances_admin_manage" on public.leave_balances;
create policy "leave_balances_admin_manage" on public.leave_balances for all to authenticated using (public.is_operations_admin()) with check (public.is_operations_admin());
drop policy if exists "leave_audit_admin_read" on public.leave_audit_logs;
create policy "leave_audit_admin_read" on public.leave_audit_logs for select to authenticated using (public.is_operations_admin());
drop policy if exists "leave_audit_insert_actor" on public.leave_audit_logs;
create policy "leave_audit_insert_actor" on public.leave_audit_logs for insert to authenticated with check (actor_id = auth.uid());

-- Notifications are only visible to their recipient; admins can create them.
drop policy if exists "notifications_read_own" on public.notifications;
create policy "notifications_read_own" on public.notifications for select to authenticated using (user_id = auth.uid());
drop policy if exists "notifications_update_own" on public.notifications;
create policy "notifications_update_own" on public.notifications for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
drop policy if exists "notifications_admin_insert" on public.notifications;
create policy "notifications_admin_insert" on public.notifications for insert to authenticated with check (public.is_operations_admin());
