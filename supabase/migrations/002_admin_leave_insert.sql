-- Allow Operations Admins to record leave on behalf of employees from the admin workspace.
drop policy if exists "leave_requests_admin_insert" on public.leave_requests;
create policy "leave_requests_admin_insert"
on public.leave_requests
for insert
to authenticated
with check (public.is_operations_admin());
