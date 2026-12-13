# Verla

Eu leio as notícias que eu escolhi, numa edição por dia. A Verla é meu
leitor de notícias personalizado: eu cadastro os feeds RSS e Atom em que
confio, sigo meus tópicos e a Verla coleta, deduplica e monta minha edição
do dia — com favoritos, leitura offline, resumos que só usam o texto
coletado (sempre com o link da fonte) e resumo por e-mail na hora que eu
escolher.

![Minha edição](capturas/edicao-1440.png)

| Landing | Minha edição no celular | Leitura |
|---|---|---|
| ![Landing](capturas/landing-390.png) | ![Edição](capturas/edicao-390.png) | ![Leitura](capturas/leitura-390.png) |

## O que eu faço com ela

- Eu adiciono uma fonte pelo endereço do feed; a Verla valida o feed de
  verdade (busca + parse) antes de eu salvar, e eu adiciono fontes públicas
  sugeridas num toque. Cada fonte tem logo, tópico e estado da coleta.
- O backend coleta minhas fontes em intervalo e sob demanda, deduplicando
  por URL canônica e por manchete normalizada entre fontes: a mesma matéria
  aparece uma vez na minha edição.
- Minha edição abre com a manchete dos tópicos que eu sigo, depois seções
  por tópico, marcadores de não lida e busca nas minhas matérias.
- Eu leio o texto coletado, favorito, salvo para offline (o app guarda
  minha edição e minhas matérias salvas), marco lida/não lida e abro o
  original.
- Eu peço um resumo: o servidor manda só o texto coletado para o OpenRouter
  (chave e modelo por ambiente) e devolve o resumo com o link da fonte. Sem
  chave, falha com erro claro — nunca inventa resumo.
- Eu recebo por e-mail (SMTP) minhas matérias não lidas na hora que eu
  escolher, e envio sob demanda pela minha conta.
- Minha conta é completa: cadastro, entrada, recuperação de senha por
  e-mail, perfil com foto, idioma (English, Português, Español), troca de
  senha e exclusão da conta.
- Eu pago o Pro (R$ 19,90/mês) com Pix, Mercado Pago ou Stripe, em 1–12
  parcelas, pagando uma parte agora e o resto depois. Webhooks têm
  assinatura verificada; o plano só liga quando está totalmente pago.

## Stack

- App: Flutter (Android + Web, projeto iOS incluído), Inter, gen-l10n com
  `app_en.arb` (template), `app_pt_BR.arb` e `app_es.arb`.
- Backend: Hono em Node 22+ com `node:sqlite`, parser real de RSS 2.0 /
  Atom / RDF (CDATA, namespaces, mídia, enclosures), nodemailer no SMTP.
- O servidor também serve o build web do Flutter quando ele existe.

## Como eu rodo

```bash
# backend
cd server && npm ci && npm run dev        # http://localhost:8787

# app (web, mesma origem quando servido pelo backend)
cd app && flutter pub get
flutter build web --release               # depois reinicio o backend
flutter run                               # aparelho/emulador Android
```

A configuração é por ambiente — veja `.env.example`. Provedor sem chave
falha com erro claro e nomeado, nunca com sucesso falso. Seed opcional com
minha conta e as fontes públicas sugeridas:

```bash
cd server && SEED_EMAIL=eu@exemplo.com SEED_PASSWORD='uma-senha-forte' npm run seed
```

## Como eu verifico

```bash
npm run check        # typecheck do servidor + flutter analyze
npm test             # vitest (parser, API, cobrança) + flutter test
npm run build:web    # build web do Flutter (limite de 2 GB via systemd-run)
npm run test:e2e     # fluxo Playwright com dublê de feed local
npm run screenshots  # capturas/ em 1440 e 390
npm run build:apk    # APK Android release (limite de 2 GB)
```

Os testes rodam num clone limpo, sem segredo e sem rede externa: feeds,
OpenRouter e provedores de pagamento são dublês locais, e o mesmo código
serve produção.

## Deploy

Nenhum deploy vem ligado. Para publicar: eu gero o build web, rodo o
servidor atrás de HTTPS com o ambiente do `.env.example`
(`PUBLIC_BASE_URL` precisa ser a origem pública para links de recuperação
e webhooks), aponto os webhooks do Mercado Pago / Stripe / Pix para
`/api/webhooks/mercadopago`, `/api/webhooks/stripe` e `/api/webhooks/pix`,
e mantenho o `DB_PATH` em armazenamento persistente.

## Licença

MIT — veja [LICENSE](LICENSE). A Inter é licenciada pela SIL Open Font
License (`app/assets/fonts/OFL.txt`). O conteúdo das notícias é das fontes;
a Verla guarda o que meus feeds publicam e sempre linka o original.
