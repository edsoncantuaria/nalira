# Contributing

I keep Nalira small and verifiable. Before I open a change I run:

```bash
npm run check
npm test
npm run build:web && npm run test:e2e
```

Rules I follow in this repo:

- No file over 500 lines, no `any`, no TODO, no `console.log` in server
  source, no native browser/OS controls in the app.
- Interface copy is neutral, with no first person, in English, Português
  and Español, with the same ARB keys in the three files.
- Providers (OpenRouter, SMTP, Mercado Pago, Stripe, Pix) are configured
  by environment only; doubles live in tests, never as a default.
- Screenshots in `capturas/` are regenerated with `npm run screenshots`
  whenever the interface changes.
