# Sellora Platform — first-stage foundation

This folder is the first-stage Sellora website project. It preserves the Sellora pink public homepage and adds a Supabase email/password sign-up and login flow, a basic member workspace, customer/project records, and simple quotation/income tools.

## Before publishing

1. In Supabase, open **SQL Editor → New query** and run `supabase_setup.sql`.
2. In Supabase **Authentication → URL Configuration**, set your production site URL and add the login/register redirect URLs.
3. Check `supabase-config.js`. It contains the project's public publishable key only. Never put a secret/service-role key in browser files.
4. Deploy the files in this folder to the connected Netlify site.
5. Create your own account, confirm your email, then follow the owner-promotion instructions at the bottom of `supabase_setup.sql`.
6. Test with a separate member account and verify that one member cannot see another member's records.

## Important limits in this release

This is not yet the complete Sellora platform. The drag-and-drop website builder, automatic publishing of customer websites, payment processing, automatic membership activation, signed private-guide download interface, marketplace, team accounts, and automated 10% platform-fee collection are not implemented.

The four guide PDFs are deliberately excluded from this public website folder. Do not upload them to the public site root. Upload them to the private `sellora-guides` Supabase Storage bucket only after reviewing the bucket policies and implementing/testing signed downloads.

Do not accept paid memberships until payment verification, package assignment, guide access, security and support procedures have been tested.
