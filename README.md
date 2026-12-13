# Verla

I read the news I chose, in one edition a day. Verla is my personalized
news reader: I register the RSS and Atom feeds I trust, follow my topics,
and Verla collects, deduplicates and lays out my edition of the day — with
favorites, offline reading, summaries that only use the collected text
(always with the source link) and an e-mail digest at the hour I choose.

![My edition](capturas/edicao-1440.png)

| Landing | My edition on mobile | Reading |
|---|---|---|
| ![Landing](capturas/landing-390.png) | ![Edition](capturas/edicao-390.png) | ![Reading](capturas/leitura-390.png) |

## What I do with it

- I add a source by feed address; Verla validates the feed for real
  (fetch + parse) before I save it, and I can add suggested public feeds
  in one tap. Each source has a logo photo, a topic and a collection state.
- The backend collects my sources on an interval and on demand,
  deduplicating by canonical URL and by normalized headline across sources,
  so the same story appears once in my edition.
- My edition opens with the lead story from the topics I follow, then
  sections by topic, unread markers and search over my stories.
- I read the collected text, favorite, save for offline (the app caches my
  edition and my saved stories), mark read/unread and open the original.
- I ask for a summary: the server sends only the collected text to
  OpenRouter (key and model by environment) and returns the summary with
  the source link. Without a key it fails with a clear error — it never
  invents a summary.
- I receive an e-mail digest of my unread stories via SMTP at the hour I
  choose, and I can send it on demand from my account.
- My account is complete: register, sign in, password recovery by e-mail,
  profile with photo, language (English, Português, Español), password
  change and account deletion.
- I pay for Pro (R$ 19,90/month) with Pix, Mercado Pago or Stripe, in
  1–12 installments, paying part now and the rest later. Webhooks are
  signature-verified; the plan turns on only when fully paid.

## Stack

- App: Flutter (Android + Web, iOS project included), Inter, gen-l10n
  with `app_en.arb` (template), `app_pt_BR.arb` and `app_es.arb`.
- Backend: Hono on Node 22+ with `node:sqlite`, a real RSS 2.0 / Atom /
  RDF parser (CDATA, namespaces, media, enclosures), nodemailer for SMTP.
- The server also serves the Flutter web build when present.

## Run it

```bash
# backend
cd server && npm ci && npm run dev        # http://localhost:8787

# app (web, same origin when served by the backend)
cd app && flutter pub get
flutter build web --release               # then restart the backend
flutter run                               # Android device/emulator
```

Configuration is by environment — see `.env.example`. Providers without
keys fail with clear, named errors instead of fake success. Optional seed
with my account and the suggested public feeds:

```bash
cd server && SEED_EMAIL=me@example.com SEED_PASSWORD='a-strong-password' npm run seed
```

## Verify

```bash
npm run check        # server typecheck + flutter analyze
npm test             # vitest (feed parser, API, billing) + flutter test
npm run build:web    # Flutter web build (2 GB limit via systemd-run)
npm run test:e2e     # Playwright flow with a local feed double
npm run screenshots  # capturas/ at 1440 and 390
npm run build:apk    # Android release APK (2 GB limit)
```

Tests run from a clean clone without secrets or external network: feeds,
OpenRouter and payment providers are doubled locally, and the same code
paths serve production.

## Deploy

No deploy is wired by default. To publish: build the web app, run the
server behind HTTPS with the environment from `.env.example` set
(`PUBLIC_BASE_URL` must be the public origin for recovery links and
webhooks), point the Mercado Pago / Stripe / Pix webhooks at
`/api/webhooks/mercadopago`, `/api/webhooks/stripe` and `/api/webhooks/pix`,
and keep `DB_PATH` on persistent storage.

## License

MIT — see [LICENSE](LICENSE). Inter is licensed under the SIL Open Font
License (`app/assets/fonts/OFL.txt`). News content belongs to its sources;
Verla stores what my feeds publish and always links back to the original.
