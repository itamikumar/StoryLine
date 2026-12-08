# Storyline — private accounts, web app and Android APK

The existing Storyline timeline planner is available as a web app and can be built into an Android debug APK by GitHub Actions. Email/password accounts and private cloud storage are provided by Supabase.

## Features

- Timeline events, story arcs, character sheets, world-building and ideas.
- Multiple projects, image attachments, themes, import and export.
- Email/password sign-up and login, email verification, password reset and logout.
- Each account's projects are stored under its own authenticated user ID.
- Supabase Row Level Security (RLS) protects project records.
- Private image storage, with object paths scoped to the signed-in user's ID.
- GitHub Actions builds a debug APK; no Android Studio installation is required.

## 1. Configure Supabase

1. Create a project in the [Supabase dashboard](https://supabase.com/dashboard).
2. Open **SQL Editor** and run the complete `supabase/schema.sql` file from this repository.
3. Open **Project Settings → API** (or **API Keys**) and copy the **Project URL** and **publishable key**. The legacy `anon` key is also supported.
4. Edit `www/supabase-config.js` and replace the placeholders:

   ```js
   window.STORYLINE_SUPABASE_CONFIG = {
     url: "https://YOUR-PROJECT.supabase.co",
     anonKey: "YOUR_PUBLIC_PUBLISHABLE_OR_ANON_KEY"
   };
   ```

   Only the public publishable/anon key belongs in this browser app. **Never put a `service_role` key or secret key in GitHub or in the app.**

5. In Supabase **Authentication → URL Configuration**, set the Site URL to your eventual website URL and add it to Redirect URLs. For GitHub Pages this is normally `https://OWNER.github.io/REPOSITORY/`. Also add `https://localhost/**` to Redirect URLs for password-reset links opened inside the Capacitor Android app.
6. In **Authentication → Providers → Email**, keep Email enabled. Email confirmation is recommended. Configure SMTP for reliable verification and password-reset delivery; Supabase's default email service has testing limits.

## 2. Get the website online

The Pages workflow publishes the contents of `www/`.

1. In the GitHub repository, open **Settings → Pages**.
2. Set **Build and deployment → Source** to **GitHub Actions**.
3. Push a commit to `main`, or manually run **Deploy Storyline Website to GitHub Pages** from the Actions tab.
4. When the workflow completes, copy the website URL shown in Settings → Pages.
5. Add that exact URL to Supabase **Authentication → URL Configuration → Redirect URLs** (and set it as the Site URL if appropriate).

**Plan note:** GitHub Pages availability for a private repository depends on the GitHub plan and repository/organization settings. If Pages is not offered, the Android build workflow can still be used; host the `www/` folder on another static host.

## 3. Build and download the Android APK

No Android Studio is required.

1. Push the configured repository to GitHub on branch `main`.
2. Open the repository's **Actions** tab.
3. Select **Build Storyline Android APK**.
4. Wait for the run to finish successfully.
5. Open the run and download the `storyline-debug-apk` artifact.
6. Extract the ZIP and install `app-debug.apk` on your Android device. Android may ask you to allow installation from that source.

Every push to `main` starts a new APK build. You can also run it manually with **Actions → Build Storyline Android APK → Run workflow**.

This workflow creates a **debug APK** for testing/personal installation. A signed release APK or Play Store AAB requires a separate signing setup and GitHub Actions secrets.

## 4. How private data is separated

- Supabase Auth creates a unique user UUID for every account.
- Every project row stores that UUID as `user_id`.
- RLS policies require `auth.uid() = user_id` for project reads, inserts, updates and deletes.
- The image bucket is private; storage policies require the first object-path folder to match the signed-in user's UUID.
- The frontend uses only the public publishable/anon key. The service-role key is not used.

The app keeps a local browser cache namespaced by account ID. A first-account migration can import old Storyline browser data or an embedded StoryLine HTML backup. Do not share a browser profile with someone you do not trust.

## Important limitations

- This is online-first: internet access is needed to sign in and sync.
- This starter does not implement a reliable offline edit queue or automatic multi-device conflict resolution.
- The app uses CDN resources for Supabase JS, JSZip, jsPDF and fonts, so those resources require internet access.
- The Android workflow builds a debug APK. It does not publish to Google Play.
