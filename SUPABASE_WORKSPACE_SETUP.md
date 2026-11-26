# Rosterly – Supabase workspace persistence setup

## What this update connects

This update adds shared Supabase persistence for the existing Rosterly workspace data:
- Employees
- Brands and processes
- Pods and assignments
- Holidays and roster entries
- The existing Inbox prototype messages

The existing UI, styling, login flow, and Supabase leave-request workflow are retained.

## Important scope note

The existing app currently keeps these workspace modules in one client-side `Data` object. To avoid a redesign or a large schema refactor, this update stores that object as a JSONB snapshot in `public.workspace_state`.

- Operations Admin can create and update the shared snapshot.
- Authenticated employees can read the shared snapshot.
- Employee-side edits are not synced back to the shared snapshot.
- Inbox content remains an in-app prototype. This does not send real emails.
- Attendance screens still contain existing demo/summary values; this update does not create a verified attendance punch-in/punch-out workflow.
- Leave requests continue to use the existing normalized Supabase leave tables.

## Setup

1. Open the Supabase project used by Rosterly.
2. Open **SQL Editor**.
3. Run the existing migrations first, if not already run:
   - `supabase/migrations/001_leave_management.sql`
   - `supabase/migrations/002_admin_leave_insert.sql`
4. Run the new migration:
   - `supabase/migrations/003_workspace_state.sql`
5. Confirm the `workspace_state` table appears under **Table Editor**.
6. Keep your local `.env` file in the project root, beside `package.json`. Use your own project credentials:

   ```env
   VITE_SUPABASE_URL=YOUR_SUPABASE_PROJECT_URL
   VITE_SUPABASE_ANON_KEY=YOUR_SUPABASE_PUBLISHABLE_OR_ANON_KEY
   ```

   Never put a `service_role` or secret key in a Vite frontend `.env` file.
7. Start the app from the folder containing `package.json`:

   ```bash
   npm install
   npm run dev
   ```

8. Sign in as the Operations Admin once. If the `workspace_state` table is empty, the app saves the current local workspace data as the initial shared snapshot.
9. Refresh the page. The workspace data should now load from Supabase.
10. Sign in from another authorized account and confirm it can view the same shared workspace.

## Build check

Run:

```bash
npm run build
```

The ZIP does not include `node_modules` or a real `.env` file. Build and live Supabase verification must be run in your local environment.
