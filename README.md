# PRATHAM SHADI WALA GHAR

## GitHub files
Keep `index.html`, `backend-config.js`, `capacitor.config.json`, `package.json`, and `codemagic.yaml` together in the repository root.

## Supabase
1. Run `supabase-setup.sql` in Supabase SQL Editor.
2. In `backend-config.js`, replace the two placeholders with the Project URL and Publishable Key.
3. Create user accounts in Supabase Authentication.
4. Add each user's UUID to `public.profiles` with role `admin` or `uploader` (first admin must be seeded manually in SQL).
5. For each user, set `active=true`. Do not use a service_role/secret key in the app.

## Important limitations
- This version uses Supabase email/password authentication, not username/password.
- User creation/revocation is not exposed in the app because secure creation of Auth users requires a trusted server/Edge Function. Do not put a service_role key in browser code.
- Admin and uploader permissions are enforced by database policies. The first admin must be created manually.
