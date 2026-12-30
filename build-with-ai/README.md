# Build With AI landing page

This directory contains the standalone landing page and Paystack return page for Abayomi Joshua's Build With AI masterclass.

## Current configuration
- Supabase project: `mcvuyajoodxlxryvxhsh`
- Public checkout function: `create-checkout`
- Paystack webhook function: `paystack-webhook`
- Payment return verification function: `verify-payment`
- Registration fee: NGN 10,000 (1,000,000 kobo)
- First cohort minimum: 20 verified paid registrations

## Required server secrets
Configure these in Supabase Dashboard > Edge Functions > Secrets:
- `PAYSTACK_SECRET_KEY`: Paystack test secret key first, then live secret key after testing.
- `PAYSTACK_CALLBACK_URL`: the absolute URL to `payment-return.html` after the site domain is decided.

Do not put Paystack secret keys in this repository or in browser code.

## Paystack webhook
After the site domain and live/test environment are selected, configure the Paystack webhook URL as:
`https://mcvuyajoodxlxryvxhsh.supabase.co/functions/v1/paystack-webhook`

The webhook verifies Paystack's HMAC SHA-512 signature and independently verifies each successful transaction with Paystack before marking a registration paid.

## Deployment
The folder is intended to be the Vercel root directory for a separate project. Do not deploy publicly until the Paystack test secret and callback URL are configured and the checkout flow has been tested end to end.
