# TCX
TCX (The Coaching Exchange): a simple marketplace where coaches sign in, upload resources, set Free or a price, and earn 85% of each sale. Next.js, Supabase and Stripe Connect. Staging only, payments in test mode.

## Status
Free-launch MVP foundation: payments stay disabled (`paid_checkout_enabled=false`); Stripe work is deferred to the paid phase.

- `db/migrations/0001_init.sql` schema + RLS; `0001_init.down.sql` rollback.
- `db/seed/staging.sql` fictional staging data (apply after the migration). Create the test moderator with a dev-only script, never via self-signup.
- `.env.example` configuration; copy to `.env` (never commit secrets).
- Split: `platform_fee_bps = 1500` in `feature_settings` (85% creator / 15% TCX).

Apply: `psql "$DATABASE_URL" -f db/migrations/0001_init.sql -f db/seed/staging.sql`. Rollback: `psql "$DATABASE_URL" -f db/migrations/0001_init.down.sql`.

Works vs. not yet built: schema, RLS, seed, rollback exist. App code (auth, upload pipeline, scanning, UI, tests, Stripe) is not built yet. Open owner decisions: Stripe fee absorption, payout timing, refund/chargeback policy, support email, policy text.
