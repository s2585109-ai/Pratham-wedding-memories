# PRATHAM SHADI WALA GHAR — Android source + secure media backend

## Included
- Existing wedding home, events, wishes, royal burgundy/gold design and Capacitor Android APK workflow.
- Supabase email/password login using username aliases; no phone OTP and no Twilio.
- Main Admin can create/revoke authorised upload accounts from inside the app.
- Main Admin can upload/delete all gallery media.
- Authorised users can upload media and delete only their own uploads.
- Visitors can view/download public gallery media. Engagement is a separate category.

## Supabase setup (required once)
1. Create a Supabase project. Phone provider can remain disabled; do not configure Twilio.
2. In Authentication settings, disable public sign-ups. Email confirmation is not needed for the synthetic username accounts created by the Edge Function.
3. In SQL Editor, run `supabase-setup.sql`.
4. Create the first Main Admin in Authentication > Users. Use an email exactly like `yourchosenusername@users.prathamshadi.com`, set a strong password, and mark email confirmed.
5. Copy the user's UUID from Auth Users. In SQL Editor run: `insert into public.app_users(id,username,role) values ('AUTH_USER_UUID','yourchosenusername','admin');`
6. Deploy `supabase/functions/manage-users/index.ts` as an Edge Function named `manage-users`. Ensure the project's standard `SUPABASE_URL`, `SUPABASE_ANON_KEY`, and `SUPABASE_SERVICE_ROLE_KEY` secrets are available to the function. The service-role key must stay server-side and must NEVER be put in the APK, GitHub source, or Codemagic variables used by the client.
7. In `www/backend-config.js`, replace only `YOUR_SUPABASE_PROJECT_URL` and `YOUR_SUPABASE_ANON_KEY` with the project's URL and anon/public key.
8. Push the project root to GitHub. Codemagic uses `codemagic.yaml` to build the Android APK.

## Main Admin workflow
Open Admin / Edit in the app and sign in with the username/password created in step 4. Under Authorised User, create usernames and temporary passwords. Share credentials privately. To remove an account, enter its username under Revoke User Access.

## Security / limitations
- Never expose the Supabase service-role key in browser code or the APK.
- Storage and database RLS enforce permissions; hiding buttons is not the security boundary.
- The gallery is public-read, so visitors can view/download uploaded media. Do not upload private or sensitive photos.
- Username login is implemented by mapping usernames to a reserved email alias domain (`@users.prathamshadi.com`). Users enter only the username in the app.
- Existing locally saved wishes/events/settings remain on the device as in the prior source; this update focuses on secure login and shared cloud gallery.
- Maximum file size is 50 MB per file; supported image/video MIME types are configured in SQL.
