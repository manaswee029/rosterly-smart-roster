# Rosterly — Supabase authentication patch

## What changed
- Replaced browser-only demo login with Supabase email/password authentication.
- Removed the login-screen role selector. The user's role is read from `public.profiles`.
- Operations Admin is granted only when `profiles.role = 'operations_admin'`; otherwise an employee profile is required.
- Supabase session persistence and automatic token refresh are enabled.
- Sign out now ends the Supabase session.
- Forgot password requests a Supabase password-reset email.
- Existing roster UI, theme, navigation and local roster data logic are otherwise retained.

## Setup
1. Install dependencies from the project root:
   `npm install`
2. Create `.env` in the project root (do not commit or share it) with:
   `VITE_SUPABASE_URL=https://YOUR_PROJECT_ID.supabase.co`
   `VITE_SUPABASE_ANON_KEY=YOUR_SUPABASE_PUBLISHABLE_KEY`
3. Use the Supabase **publishable** key (`sb_publishable_...`). Never put the secret key (`sb_secret_...`) in a frontend `.env`.
4. Ensure the Supabase SQL migration `supabase/migrations/001_leave_management.sql` has been run.
5. In Supabase Authentication → Users, create the user. Then create a matching `public.profiles` row with the exact same Auth user UUID. Use role `operations_admin` for the admin or `employee` for an employee.
6. Run `npm run dev` and sign in with that user's email and password.

## Password reset
The Forgot password link calls Supabase `resetPasswordForEmail`. Configure the Supabase Auth Site URL and Redirect URLs to include your local app URL (for example `http://localhost:5173`) and your production URL. Email delivery requires working SMTP/email configuration in Supabase. The password recovery redirect currently returns to the app; a dedicated in-app password-update screen is a separate next step.

## Important scope note
This patch connects authentication and role lookup only. Roster, inbox, attendance and other existing workspace data are still stored in browser local storage; they have not yet been migrated to Supabase tables.


## Supabase workspace persistence

See [SUPABASE_WORKSPACE_SETUP.md](./SUPABASE_WORKSPACE_SETUP.md) for the additional `003_workspace_state.sql` migration and setup steps.
