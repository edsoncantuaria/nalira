import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import 'models.dart';
import 'theme.dart';
import 'widgets.dart';

String relativeTime(BuildContext context, DateTime when) {
  final diff = DateTime.now().difference(when);
  final locale = Localizations.localeOf(context).languageCode;
  if (diff.inMinutes < 60) {
    final m = diff.inMinutes < 1 ? 1 : diff.inMinutes;
    return locale == 'pt' ? 'há $m min' : locale == 'es' ? 'hace $m min' : '$m min ago';
  }
  if (diff.inHours < 24) {
    final h = diff.inHours;
    return locale == 'pt' ? 'há $h h' : locale == 'es' ? 'hace $h h' : '$h h ago';
  }
  final d = diff.inDays;
  return locale == 'pt' ? 'há $d d' : locale == 'es' ? 'hace $d d' : '$d d ago';
}

/// One river row: headline in Lora, the 6px red square for unread,
/// source with logo and time, favorite and offline states.
class ArticleRow extends StatelessWidget {
  const ArticleRow({
    super.key,
    required this.article,
    required this.onTap,
    required this.onFavorite,
    this.selected = false,
  });

  final Article article;
  final VoidCallback onTap;
  final VoidCallback onFavorite;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label: '${article.title} — ${article.sourceName}',
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: NaliraColors.linha)),
            color: selected ? NaliraColors.acentoSuave : Colors.transparent,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 14,
                child: article.read
                    ? const SizedBox(width: 6)
                    : Container(
                        width: 6, height: 6,
                        margin: const EdgeInsets.only(top: 7),
                        decoration: BoxDecoration(
                          color: NaliraColors.acento,
                          borderRadius: BorderRadius.circular(1.5),
                        ),
                      ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      article.title,
                      style: TextStyle(
                        fontFamily: 'Lora',
                        fontSize: 15.5,
                        height: 1.3,
                        fontWeight: FontWeight.w600,
                        color: article.read
                            ? NaliraColors.tintaSecundaria
                            : NaliraColors.tinta,
                      ),
                    ),
                    if (article.summary.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        article.summary,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Mulish',
                          fontSize: 12.5,
                          color: NaliraColors.tintaSecundaria,
                        ),
                      ),
                    ],
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        PhotoAvatar(
                            photo: article.sourceLogo,
                            name: article.sourceName,
                            size: 16,
                            radius: 3),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            '${article.sourceName} · ${relativeTime(context, article.publishedAt)}'
                            '${article.read ? ' · ${l10n.read}' : ''}',
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                        if (article.offline) ...[
                          const SizedBox(width: 6),
                          const Icon(Icons.download_done,
                              size: 15, color: NaliraColors.ok),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: article.favorite ? l10n.unfavorite : l10n.favorite,
                icon: Icon(
                  article.favorite ? Icons.star : Icons.star_border,
                  size: 19,
                  color: article.favorite
                      ? NaliraColors.acento
                      : NaliraColors.tintaSecundaria,
                ),
                onPressed: onFavorite,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MarkerTab(label: 'Nalira'),
          const SizedBox(height: 16),
          Text(title, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(body, style: Theme.of(context).textTheme.bodyMedium),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 18),
            FilledButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}

String errorMessage(BuildContext context, Object error) {
  final l10n = AppLocalizations.of(context);
  final code = error.toString();
  if (code.contains('credenciais_invalidas')) return l10n.errorCredentials;
  if (code.contains('email_em_uso')) return l10n.errorEmailInUse;
  if (code.contains('senha_curta')) return l10n.errorShortPassword;
  if (code.contains('resumo_nao_configurado')) return l10n.summaryUnavailable;
  if (code.contains('smtp_nao_configurado')) return l10n.smtpUnavailable;
  if (code.contains('provedor_nao_configurado')) return l10n.providerUnavailable;
  if (code.contains('feed') || code.contains('url_')) return l10n.feedInvalid;
  if (code.contains('dados_invalidos') || code.contains('valor_invalido') ||
      code.contains('parcelas_invalidas') || code.contains('imagem_invalida')) {
    return l10n.errorInvalidData;
  }
  return l10n.errorGeneric;
}
