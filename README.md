# AJ Growth Academy

The root of this repository is the AJ Growth Academy website. The two programme pages live under it as routes in the same static site.

## Site structure

```text
/
├── index.html
├── digital-advertising/
│   └── index.html
├── build-with-ai/
│   ├── index.html
│   ├── payment-return.html
│   └── README.md
├── vercel.json
└── README.md
```

## Routes

- `/` — AJ Growth Academy homepage
- `/digital-advertising/` — Digital Advertising masterclass
- `/build-with-ai/` — Build With AI masterclass
- `/build-with-ai/payment-return.html` — Build With AI payment verification return page

The old `/ads page` source file is retained for preservation. The Vercel configuration redirects its legacy URL to `/digital-advertising/`.

## Deploy to Vercel

Import this GitHub repository and use these settings:

- **Framework Preset:** Other
- **Root Directory:** `./` (repository root)
- **Build Command:** leave empty
- **Install Command:** leave empty
- **Output Directory:** leave empty / default

This is a static HTML site. Vercel serves the root and programme folders directly. Do not set `build-with-ai` as the Vercel root directory; doing so would hide the Academy homepage and Digital Advertising page.

After the first deployment, connect the chosen custom domain to this one Vercel project. Vercel will provide the exact DNS records to add. Do not create separate Vercel projects for the programme routes.

## Build With AI checkout

The Build With AI page uses the existing Supabase project and Edge Functions:

- `create-checkout` starts Paystack checkout.
- `paystack-webhook` receives Paystack payment events.
- `verify-payment` verifies the transaction on the return page.

The browser uses the Supabase project URL and publishable key. The Paystack secret key must remain in Supabase Edge Function Secrets and must never be committed here.

**Before accepting payments on a new production domain:** set the Supabase Edge Function secret `PAYSTACK_CALLBACK_URL` to the full absolute URL of the deployed return page, for example `https://YOUR-DOMAIN/build-with-ai/payment-return.html`. Then run a complete test payment and confirm the registration is recorded as paid. Configure the Paystack webhook URL in Paystack Dashboard as:

`https://mcvuyajoodxlxryvxhsh.supabase.co/functions/v1/paystack-webhook`

Do not assume payment configuration is correct just because the static pages deploy.

## Digital Advertising page

The existing Digital Advertising masterclass page has been preserved byte-for-byte and placed at `/digital-advertising/`. Its existing copy, embedded image, and Paystack checkout link have not been rewritten. Review its offer, date/countdown and payment link before promoting it again, because those details may belong to an earlier campaign.

## Important

This repository contains the website frontend. Supabase database tables, Edge Functions, Paystack dashboard settings and secrets are external services and are not copied into GitHub by this website consolidation.


## Admin dashboard

The private academy management portal is available at `/admin/` after deployment. It uses Supabase Auth magic-link sign-in and database Row Level Security. The only currently allowlisted administrator is the academy owner email configured in the SQL migration. Add the deployed site's origin to Supabase Authentication → URL Configuration → Redirect URLs before using magic-link sign-in. Never put Supabase service-role keys or Paystack secret keys in this repository.
