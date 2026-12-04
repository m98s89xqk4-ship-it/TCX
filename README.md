# TCX
TCX (The Coaching Exchange): a simple marketplace where coaches sign in, upload resources, set Free or a price, and earn 85% of each sale. Next.js, Supabase and Stripe Connect. Staging only, payments in test mode.

## Status
An interactive design preview is available in `index.html`. Open it in a browser, or serve this directory with `python3 -m http.server 8000` and visit `http://localhost:8000`. It uses fictional data and simulates accounts, uploads, downloads and moderation in memory; changes disappear on refresh. It is not a functioning marketplace.

The owner has requested Stripe and live payments, with full refunds requested within 14 days and reviewed by an admin. **Neither Stripe nor refunds are implemented yet.** Keep payments disabled (`paid_checkout_enabled=false`) until the complete integration and safeguards are implemented and verified. Do not put keys in the repository.

- `db/migrations/0001_init.sql` schema + RLS; `0001_init.down.sql` rollback.
- `db/seed/staging.sql` fictional staging data (apply after the migration). Create the test moderator with a dev-only script, never via self-signup.
- `.env.example` configuration; copy to `.env` (never commit secrets).
- Split: `platform_fee_bps = 1500` in `feature_settings` (85% creator / 15% TCX).

Apply: `psql "$DATABASE_URL" -f db/migrations/0001_init.sql -f db/seed/staging.sql`. Rollback: `psql "$DATABASE_URL" -f db/migrations/0001_init.down.sql`.

Works vs. not yet built: interactive mockup, schema, RLS, seed and rollback exist. Real app code (auth, upload pipeline, scanning, functional marketplace, tests, Stripe and refunds) is not built yet. Open owner decisions: Stripe fee absorption, payout timing, chargeback policy, support email and final policy text.
