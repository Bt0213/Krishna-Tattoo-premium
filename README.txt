KRISHNA TATTOO STUDIO — FINAL DEPLOY PACKAGE

FILES
- index.html: full public site, embedded portfolio images, existing sections, Tattoo Generator (SVG download), ₹350/sq. inch calculator, and new “Book this design on WhatsApp” button.
- admin.html: separate owner admin login/gallery manager.
- supabase-setup.sql: Auth allow-list, RLS policies, gallery table and storage bucket policies.

DEPLOY ON VERCEL (PHONE FRIENDLY)
1. Keep all 3 files in the project root (same folder, not inside another nested folder).
2. Upload/deploy the folder using Vercel Drop. The homepage is index.html; admin URL is /admin.html.
3. Public URL: https://krishnatattoostudio.vercel.app/
4. Admin URL: https://krishnatattoostudio.vercel.app/admin.html

SECURE ADMIN SETUP — DO THESE STEPS BEFORE HANDING IT TO CLIENT
1. Create a Supabase project.
2. In Supabase Authentication, create/invite the client's owner email as a user. Disable public sign-ups so random visitors cannot create accounts. Use a unique strong password and enable MFA if available.
3. Open Supabase SQL Editor and run the full supabase-setup.sql file.
4. In Authentication > Users, copy the client's user UUID (not the email).
5. At the bottom of the SQL file, run the allow-list insert after replacing YOUR_AUTH_USER_UUID:
   insert into public.admins (user_id) values ('CLIENT-USER-UUID');
6. Open /admin.html. Enter the Supabase Project URL and the publishable/anon key (NOT service_role/secret key). Save connection and sign in with the client's Auth email/password.
7. To show admin-uploaded images in the public site's “Latest Studio Uploads” area, edit index.html and replace the two placeholders in the optional live gallery script:
   PASTE_SUPABASE_PROJECT_URL_HERE
   PASTE_SUPABASE_PUBLISHABLE_OR_ANON_KEY_HERE
   Use the same Project URL and publishable/anon key. Redeploy index.html.
8. Test logged out: /admin.html must not allow gallery changes. Sign in as client and test upload/delete. Confirm the public site can read published gallery items but cannot upload/delete.

SECURITY NOTES
- The admin page URL is not a password. Anyone may open it, but only an Auth user whose UUID is in public.admins can manage gallery data.
- RLS on gallery and storage is the actual security boundary. Keep the SQL policies enabled.
- The publishable/anon key is designed to be present in frontend code. NEVER use or paste a Supabase service_role/secret key in index.html, admin.html, Vercel static files, or a browser.
- Only add the client's user UUID to public.admins. Do not add public users.
- The generator creates a concept SVG, not a final stencil. WhatsApp pre-fills the design details and the SVG downloads; customer must attach the downloaded SVG in WhatsApp manually because click-to-chat cannot attach files automatically.
