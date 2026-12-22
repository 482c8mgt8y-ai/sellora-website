SELLORA PLATFORM STARTER — SETUP NOTES

This project keeps your original Sellora homepage and adds an initial Supabase-connected member area.

IMPORTANT: This is a first working foundation, not the complete promised platform. It currently includes:
- Supabase email/password registration and login
- Member workspace
- Member-owned project and customer records
- Basic quotation print helper and income/expense calculator
- Database schema and RLS policies
- Private guide-storage bucket design

Not yet implemented: live payment processing, automated membership activation, full drag-and-drop website builder, automatic customer-site publishing, marketplace, team accounts, automatic 10% fee collection, and secure guide downloads via signed URLs in the UI.

1. Supabase setup
- Open Supabase > SQL Editor > New query.
- Paste and run supabase_setup.sql.
- In Authentication > URL Configuration, add your Netlify site URL to Site URL and Redirect URLs. Add http://localhost:8888/** if testing locally.
- Create your own account on register.html.
- After confirming your email, use the commented admin SQL at the bottom of supabase_setup.sql, replacing the email with your own owner email. Run it separately. Never make a member an admin.

2. Private training guides
- The four PDF files are intentionally NOT in the public website root.
- Upload them into the private Supabase Storage bucket named sellora-guides using object paths guide-1/guide.pdf, guide-2/guide.pdf, guide-3/guide.pdf, guide-4/guide.pdf.
- The included storage policy restricts reads by active package. The dashboard UI still needs signed-download buttons added before the guides are usable there.

3. Netlify deployment
- Upload the contents of this project folder to your existing GitHub repository, replacing the old website files.
- Netlify should redeploy from the connected repository.
- The Supabase URL and publishable key are in supabase-config.js. This key is designed for browser use; never add a secret/service-role key to this file.

4. Security and launch
- Keep Supabase Row Level Security enabled.
- Verify your owner/admin account works.
- Test with a separate test member account.
- Do not accept paid memberships until payment verification, package assignment, private guide access and support processes are tested.
