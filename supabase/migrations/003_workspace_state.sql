-- Rosterly shared workspace snapshot
-- Operations Admin writes the shared workspace; signed-in users can read it.
-- This stores the existing app's workspace data without changing its UI.

create table if not exists public.workspace_state (
  id text primary key check (id = 'main'),
  payload jsonb not null default '{}'::jsonb,
  updated_by uuid references auth.users(id) on delete set null,
  updated_at timestamptz not null default now()
);

alter table public.workspace_state enable row level security;

drop policy if exists "workspace_state_read_authenticated" on public.workspace_state;
create policy "workspace_state_read_authenticated"
on public.workspace_state
for select
to authenticated
using (true);

drop policy if exists "workspace_state_insert_admin" on public.workspace_state;
create policy "workspace_state_insert_admin"
on public.workspace_state
for insert
to authenticated
with check (public.is_operations_admin());

drop policy if exists "workspace_state_update_admin" on public.workspace_state;
create policy "workspace_state_update_admin"
on public.workspace_state
for update
to authenticated
using (public.is_operations_admin())
with check (public.is_operations_admin());

grant select, insert, update on public.workspace_state to authenticated;

create or replace function public.set_workspace_state_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists workspace_state_updated_at on public.workspace_state;
create trigger workspace_state_updated_at
before update on public.workspace_state
for each row execute function public.set_workspace_state_updated_at();
