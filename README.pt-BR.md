# Nalira

Notícias escolhidas, numa edição por dia. A Nalira é um leitor de notícias
personalizado: feeds RSS e Atom de confiança e tópicos seguidos, e a
Nalira coleta, deduplica e monta a edição do dia — com favoritos, leitura
offline, resumos que só usam o texto coletado (sempre com o link da
fonte) e resumo por e-mail na hora escolhida.

![Edição](capturas/edicao-1440.png)

| Landing | Edição no celular | Leitura |
|---|---|---|
| ![Landing](capturas/landing-390.png) | ![Edição](capturas/edicao-390.png) | ![Leitura](capturas/leitura-390.png) |

## O que dá para fazer

- Fonte adicionada pelo endereço do feed; a Nalira valida o feed de
  verdade (busca + parse) antes de salvar, e fontes públicas sugeridas
  entram num toque. Cada fonte tem logo, tópico e estado da coleta.
- O backend coleta as fontes em intervalo e sob demanda, deduplicando
  por URL canônica e por manchete normalizada entre fontes: a mesma matéria
  aparece uma vez na edição.
- A edição abre com a manchete dos tópicos seguidos, depois seções
  por tópico, marcadores de não lida e busca nas matérias.
- Leitura do texto coletado, favoritos, offline (o app guarda a edição
  e as matérias salvas), lida/não lida, marcar tudo como lido com desfazer
  e abertura do original.
- Pastas agrupam fontes na coluna de fontes; exportação e importação OPML
  movem a lista de fontes com validação real do feed na importação.
- Relatório de leitura na conta (lidas/não lidas, favoritas, offline,
  últimos 7 dias, por tópico) e exportação completa dos dados da conta.
- Resumo sob demanda: o servidor manda só o texto coletado para o OpenRouter
  (chave e modelo por ambiente) e devolve o resumo com o link da fonte. Sem
  chave, falha com erro claro — nunca inventa resumo.
- Matérias não lidas por e-mail (SMTP) na hora escolhida, com envio
  sob demanda pela conta.
- Conta completa: cadastro, entrada, recuperação de senha por
  e-mail, perfil com foto, idioma (English, Português, Español), troca de
  senha e exclusão da conta.
- Pro (R$ 19,90/mês) com Pix, Mercado Pago ou Stripe, em 1–12
  parcelas, pagando uma parte agora e o resto depois. Webhooks têm
  assinatura verificada; o plano só liga quando está totalmente pago.

## Stack

- App: Flutter (Android + Web, projeto iOS incluído), Lora nas manchetes
  e no texto de leitura e Mulish na interface (embutidas, OFL), gen-l10n com
  `app_en.arb` (template), `app_pt_BR.arb` e `app_es.arb`.
- Backend: Hono em Node 22+ com `node:sqlite`, parser real de RSS 2.0 /
  Atom / RDF (CDATA, namespaces, mídia, enclosures), nodemailer no SMTP.
- O servidor também serve o build web do Flutter quando ele existe.

## Como rodar

```bash
# backend
cd server && npm ci && npm run dev        # http://localhost:8787

# app (web, mesma origem quando servido pelo backend)
cd app && flutter pub get
flutter build web --release               # depois reiniciar o backend
flutter run                               # aparelho/emulador Android
```

A configuração é por ambiente — veja `.env.example`. Provedor sem chave
falha com erro claro e nomeado, nunca com sucesso falso. Seed opcional com
conta e as fontes públicas sugeridas:

```bash
cd server && SEED_EMAIL=eu@exemplo.com SEED_PASSWORD='uma-senha-forte' npm run seed
```

## Como verificar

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

Nenhum deploy vem ligado. Para publicar: gerar o build web, rodar o
servidor atrás de HTTPS com o ambiente do `.env.example`
(`PUBLIC_BASE_URL` precisa ser a origem pública para links de recuperação
e webhooks), apontar os webhooks do Mercado Pago / Stripe / Pix para
`/api/webhooks/mercadopago`, `/api/webhooks/stripe` e `/api/webhooks/pix`,
e manter o `DB_PATH` em armazenamento persistente.

## Licença

MIT — veja [LICENSE](LICENSE). Lora e Mulish são licenciadas pela SIL Open Font
License (`app/assets/fonts/OFL.txt`). O conteúdo das notícias é das fontes;
a Nalira guarda o que os feeds publicam e sempre linka o original.
