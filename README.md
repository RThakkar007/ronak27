# ClearNest — Home Services

This Next.js storefront currently displays a public holding page. Online
bookings and payment processing are intentionally unavailable until the
business's actual service catalog, prices, coverage, availability, database,
authentication, and payment configuration are verified.

## Current safeguards

- The public site does not show sample services, addresses, prices, providers,
  reviews, bookings, or tracking data.
- The server-side booking and payment endpoints return `503 Service Unavailable`
  on Next.js hosts.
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

The project is configured for Vercel (`vercel.json`) and GitHub Pages. Pushing
to `main` runs `.github/workflows/deploy-pages.yml` and publishes the static
holding page at `https://rthakkar007.github.io/ronak27/`.

In the repository, open **Settings → Pages** and set the build/deployment
source to **GitHub Actions** if it is not already selected. The workflow needs
GitHub Actions enabled and Pages deployment permission.

GitHub Pages serves static files only. The workflow omits the disabled booking
and payment POST API handlers from its static artifact; it does not enable or
simulate either flow. The source endpoints remain in the repository for the
Next.js/Vercel server build. The statically exported health endpoint reports
`bookingsEnabled: false`. The public holding page continues to say that
bookings are unavailable.

Do not enable real bookings by adding environment variables: booking, payment,
and tracking flows are not implemented or enabled in this release.
