# ClearNest — Home Services

This Next.js storefront currently displays a public holding page. Online
bookings and payment processing are intentionally unavailable until the
business's actual service catalog, prices, coverage, availability, database,
authentication, and payment configuration are verified.

## Current safeguards

- The public site does not show sample services, addresses, prices, providers,
  reviews, bookings, or tracking data.
- Booking and payment endpoints return `503 Service Unavailable`.
- `.env.example` contains placeholders only; these variables are not consumed
  by the current storefront.
- The Supabase migration creates an empty schema and does not seed or delete
  records. It has not been run against a production database.

Before any production migration or data cleanup, identify the database used by
the deployment, run a read-only audit, and verify a recoverable backup. Never
delete records unless they are positively identified as demo data and have no
real activity linked to them.

## Local development

```sh
npm install
npm run dev
```

For a production build:

```sh
npm run build
npm start
```

## Deployment

The project is configured for Vercel (`vercel.json`). Connect the intended
GitHub repository and deploy from its configured production branch. Do not
enable real bookings by adding environment variables: booking, payment, and
tracking flows are not implemented or enabled in this release.
