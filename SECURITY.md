# Security

- Passwords are hashed with scrypt and a per-user salt; sessions are
  random tokens stored hashed, expiring in 30 days.
- Feed URLs are validated server-side with an SSRF guard (private hosts
  are rejected unless `ALLOW_PRIVATE_FEEDS=1`, which is for tests only),
  plus fetch timeout and size limits.
- Password recovery tokens are single-use, expire in one hour and are
  only delivered by e-mail via SMTP.
- Payment webhooks (Mercado Pago, Stripe, Pix) are accepted only with a
  valid signature; unsigned calls are rejected.
- Secrets come from the environment only (see `.env.example`). I never
  commit a real `.env`.

I report a vulnerability by opening a private issue on the repository.
