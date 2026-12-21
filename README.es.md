# Nalira

Noticias elegidas, en una edición al día. Nalira es un lector de noticias
personalizado: feeds RSS y Atom de confianza y temas seguidos, y Nalira
recopila, deduplica y arma la edición del día — con favoritos, lectura
sin conexión, resúmenes que solo usan el texto recopilado (siempre con
el enlace de la fuente) y resumen por correo a la hora elegida.

![Edición](capturas/edicao-1440.png)

| Landing | Edición en el móvil | Lectura |
|---|---|---|
| ![Landing](capturas/landing-390.png) | ![Edición](capturas/edicao-390.png) | ![Lectura](capturas/leitura-390.png) |

## Lo que permite hacer

- Fuentes agregadas por la dirección del feed; Nalira valida el feed de
  verdad (descarga + parse) antes de guardarla, y las fuentes públicas
  sugeridas entran en un toque. Cada fuente tiene logo, tema y estado de recopilación.
- El backend recopila las fuentes en intervalo y bajo demanda, deduplicando
  por URL canónica y por titular normalizado entre fuentes: la misma nota
  aparece una vez en la edición.
- La edición abre con el titular de los temas seguidos, luego secciones
  por tema, marcadores de no leída y búsqueda en las notas.
- Lectura del texto recopilado, favoritos, guardado sin conexión (la app
  guarda la edición y las notas guardadas), leída/no leída, marcar todo
  como leído con deshacer y apertura del original.
- Las carpetas agrupan fuentes en la columna de fuentes; la exportación e
  importación OPML mueve la lista de fuentes con validación real al importar.
- Informe de lectura en la cuenta (leídas/no leídas, favoritas, sin
  conexión, últimos 7 días, por tema) y exportación completa de datos.
- Resumen bajo demanda: el servidor envía solo el texto recopilado a OpenRouter
  (clave y modelo por entorno) y devuelve el resumen con el enlace de la
  fuente. Sin clave, falla con un error claro — nunca inventa un resumen.
- Notas sin leer por correo (SMTP) a la hora elegida, con envío bajo
  demanda desde la cuenta.
- Cuenta completa: registro, entrada, recuperación de contraseña por
  correo, perfil con foto, idioma (English, Português, Español), cambio de
  contraseña y eliminación de la cuenta.
- Pro (R$ 19,90/mes) con Pix, Mercado Pago o Stripe, en 1–12
  cuotas, pagando una parte ahora y el resto después. Los webhooks tienen
  firma verificada; el plan solo se activa cuando está totalmente pagado.

## Stack

- App: Flutter (Android + Web, proyecto iOS incluido), Lora en titulares
  y texto de lectura y Mulish en la interfaz (incrustadas, OFL), gen-l10n con
  `app_en.arb` (template), `app_pt_BR.arb` y `app_es.arb`.
- Backend: Hono en Node 22+ con `node:sqlite`, parser real de RSS 2.0 /
  Atom / RDF (CDATA, namespaces, medios, enclosures), nodemailer en SMTP.
- El servidor también sirve el build web de Flutter cuando existe.

## Cómo ejecutar

```bash
# backend
cd server && npm ci && npm run dev        # http://localhost:8787

# app (web, mismo origen cuando lo sirve el backend)
cd app && flutter pub get
flutter build web --release               # luego reiniciar el backend
flutter run                               # dispositivo/emulador Android
```

La configuración es por entorno — ver `.env.example`. Un proveedor sin
clave falla con un error claro y nombrado, nunca con éxito falso. Seed
opcional con cuenta y las fuentes públicas sugeridas:

```bash
cd server && SEED_EMAIL=yo@ejemplo.com SEED_PASSWORD='una-clave-fuerte' npm run seed
```

## Cómo verificar

```bash
npm run check        # typecheck del servidor + flutter analyze
npm test             # vitest (parser, API, cobro) + flutter test
npm run build:web    # build web de Flutter (límite de 2 GB vía systemd-run)
npm run test:e2e     # flujo Playwright con doble de feed local
npm run screenshots  # capturas/ en 1440 y 390
npm run build:apk    # APK Android release (límite de 2 GB)
```

Las pruebas corren en un clon limpio, sin secretos y sin red externa:
feeds, OpenRouter y proveedores de pago son dobles locales, y el mismo
código sirve producción.

## Deploy

Ningún deploy viene activado. Para publicar: generar el build web,
ejecutar el servidor tras HTTPS con el entorno de `.env.example`
(`PUBLIC_BASE_URL` debe ser el origen público para enlaces de recuperación
y webhooks), apuntar los webhooks de Mercado Pago / Stripe / Pix a
`/api/webhooks/mercadopago`, `/api/webhooks/stripe` y `/api/webhooks/pix`,
y mantener `DB_PATH` en almacenamiento persistente.

## Licencia

MIT — ver [LICENSE](LICENSE). Lora y Mulish están licenciadas bajo la SIL Open Font
License (`app/assets/fonts/OFL.txt`). El contenido de las noticias es de
sus fuentes; Nalira guarda lo que los feeds publican y siempre enlaza el
original.
