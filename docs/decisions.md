# Decisions

- **Flutter + Hono, not a web framework.** The product is a reading app;
  Android and web share one codebase and the backend stays a small Hono
  service on `node:sqlite`, serving the web build on the same origin.
- **Own RSS/Atom parser.** Feeds in the wild use CDATA, namespaces
  (`dc:creator`, `content:encoded`, `media:content`), Atom link relations
  and enclosures. The parser handles those directly and is covered by
  fixtures; no feed library dependency to drift.
- **Deduplication by canonical URL and normalized headline.** The same
  story syndicated by two sources is one story in my edition. Tracking
  parameters are stripped before hashing.
- **Summaries only from collected text.** The model never sees anything
  beyond what the feed published, the answer is cached per article, and
  the source link always travels with the summary. Without
  `OPENROUTER_API_KEY` the endpoint returns a named error.
- **Providers by environment, doubles only in tests.** SMTP, OpenRouter,
  Mercado Pago, Stripe and Pix are real integrations selected by env;
  missing configuration is a clear error, never a fake success. Tests use
  a local feed double and injected fetch/mailer.
- **Partial payment is a first-class state.** A checkout may pay part of
  the plan now; the remainder stays open on the same payment and can be
  settled later via Pix. The plan activates only at full payment, and
  every webhook is signature-verified and idempotent.
- **Sober work surface.** The app is dense and neutral (gray/ink, Inter
  13–14px, structured lists, thin borders); the toasted-mustard identity
  lives on the landing field and in fine accents (edition rule, marker,
  selection). No saturated blocks, no tilted stamps, no display type.
- **Offline by cache, not by sync engine.** The app caches my last
  edition and every story I save for offline in local storage; the server
  remains the source of truth when I am back online.
