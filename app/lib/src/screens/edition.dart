import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../article_widgets.dart';
import '../widgets.dart';
import 'reader.dart';

/// Edition of the day as a newspaper page under the edition rule: lead
/// headline across the top, then each topic section in two headline
/// columns split by a vertical rule (one column on the phone).
class EditionScreen extends StatefulWidget {
  const EditionScreen({super.key, required this.state});

  final AppState state;

  @override
  State<EditionScreen> createState() => _EditionScreenState();
}

class _EditionScreenState extends State<EditionScreen> {
  bool _collecting = false;
  String _search = '';
  bool _unreadOnly = false;

  Future<void> _collect() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _collecting = true);
    try {
      final inserted = await widget.state.collectAll();
      if (mounted) showToast(context, l10n.collectedNew(inserted));
    } on Exception catch (error) {
      if (mounted) showToast(context, errorMessage(context, error), error: true);
    } finally {
      if (mounted) setState(() => _collecting = false);
    }
  }

  void _open(Article article) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReaderScreen(state: widget.state, article: article),
      ),
    );
  }

  Future<void> _toggleFavorite(Article article) async {
    try {
      await widget.state
          .setArticleState(article.id, favorite: !article.favorite);
      await widget.state.loadEdition();
    } on Exception catch (error) {
      if (mounted) showToast(context, errorMessage(context, error), error: true);
    }
  }

  bool _matches(Article article) =>
      (!_unreadOnly || !article.read) &&
      (_search.isEmpty ||
          article.title.toLowerCase().contains(_search.toLowerCase()) ||
          article.sourceName.toLowerCase().contains(_search.toLowerCase()));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        final edition = widget.state.edition;
        final locale = Localizations.localeOf(context).toString();
        final today = DateFormat.yMMMMEEEEd(locale).format(DateTime.now());
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 880),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.editionTitle,
                              style: Theme.of(context).textTheme.headlineLarge),
                          const SizedBox(height: 3),
                          Text(
                            today,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: _collecting ? null : _collect,
                      icon: const Icon(Icons.sync, size: 17),
                      label: Text(
                          _collecting ? l10n.collecting : l10n.collectNow),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (edition == null)
                  EditionRule(marker: l10n.editionNumber)
                else ...[
                  const EditionRule(),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      if (edition.unread > 0)
                        FilterChip(
                          label: Text(l10n.unreadCount(edition.unread)),
                          selected: _unreadOnly,
                          onSelected: (value) =>
                              setState(() => _unreadOnly = value),
                          selectedColor: VerlaColors.acento,
                          checkmarkColor: VerlaColors.superficie,
                          backgroundColor: VerlaColors.superficie,
                          side: const BorderSide(color: VerlaColors.linha),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6)),
                          labelStyle: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                            color: _unreadOnly
                                ? VerlaColors.superficie
                                : VerlaColors.tinta,
                          ),
                        ),
                      if (edition.unread > 0) const SizedBox(width: 10),
                      Text(l10n.sourcesCount(edition.sources),
                          style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ],
                if (widget.state.editionFromCache) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.cloud_off_outlined,
                          size: 16, color: VerlaColors.aviso),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(l10n.offlineBanner,
                            style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: VerlaColors.aviso)),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 14),
                TextField(
                  onChanged: (value) => setState(() => _search = value),
                  style: const TextStyle(fontSize: 14),
                  decoration: InputDecoration(
                    labelText: l10n.searchStories,
                    prefixIcon: const Icon(Icons.search, size: 19),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                if (edition == null && widget.state.loading)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 48),
                    child: Text(l10n.loading),
                  )
                else if (edition == null || edition.isEmpty)
                  EmptyState(
                    title: l10n.editionEmptyTitle,
                    body: l10n.editionEmptyBody,
                    actionLabel: l10n.collectNow,
                    onAction: _collect,
                  )
                else ...[
                  if (edition.lead != null && _matches(edition.lead!))
                    _LeadStory(
                      article: edition.lead!,
                      onTap: () => _open(edition.lead!),
                      onFavorite: () => _toggleFavorite(edition.lead!),
                    ),
                  for (final section in edition.sections) ...[
                    if (section.articles.any(_matches)) ...[
                      const SizedBox(height: 22),
                      MarkerTab(label: section.topic, icon: Icons.topic_outlined),
                      const SizedBox(height: 4),
                      _ArticleColumns(
                        articles: section.articles.where(_matches).toList(),
                        onTap: _open,
                        onFavorite: _toggleFavorite,
                      ),
                    ],
                  ],
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LeadStory extends StatelessWidget {
  const _LeadStory({
    required this.article,
    required this.onTap,
    required this.onFavorite,
  });

  final Article article;
  final VoidCallback onTap;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 700;
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MarkerTab(label: l10n.editionLead, icon: Icons.push_pin_outlined),
        const SizedBox(height: 10),
        Text(
          article.title,
          style: TextStyle(
            fontSize: wide ? 20 : 18, height: 1.25,
            fontWeight: FontWeight.w600, color: VerlaColors.tinta,
          ),
        ),
        if (article.summary.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            article.summary,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 14, height: 1.5, color: VerlaColors.tintaSecundaria,
            ),
          ),
        ],
        const SizedBox(height: 10),
        Row(
          children: [
            PhotoAvatar(
                photo: article.sourceLogo, name: article.sourceName, size: 20),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                '${article.sourceName} · ${relativeTime(context, article.publishedAt)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            IconButton(
              tooltip: article.favorite ? l10n.unfavorite : l10n.favorite,
              icon: Icon(
                article.favorite ? Icons.star : Icons.star_border,
                color: article.favorite
                    ? VerlaColors.acento
                    : VerlaColors.tintaSecundaria,
              ),
              onPressed: onFavorite,
            ),
          ],
        ),
      ],
    );
    return Semantics(
      button: true,
      label: '${article.title} — ${article.sourceName}',
      child: InkWell(
        onTap: onTap,
        hoverColor: Colors.transparent,
        focusColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: VerlaColors.linha),
            ),
          ),
          child: wide && article.imageUrl.isNotEmpty
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: text),
                    const SizedBox(width: 22),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.network(
                        article.imageUrl, width: 260, height: 168,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const SizedBox(width: 260),
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (article.imageUrl.isNotEmpty) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Image.network(
                          article.imageUrl, width: double.infinity,
                          height: 190, fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const SizedBox.shrink(),
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                    text,
                  ],
                ),
        ),
      ),
    );
  }
}

/// Headlines in two newspaper columns with a vertical rule between them
/// on wide screens; a single ruled column on the phone. Reading order
/// stays left-to-right, row by row.
class _ArticleColumns extends StatelessWidget {
  const _ArticleColumns({
    required this.articles,
    required this.onTap,
    required this.onFavorite,
  });

  final List<Article> articles;
  final ValueChanged<Article> onTap;
  final ValueChanged<Article> onFavorite;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 700;
    Widget row(Article article) => ArticleRow(
          article: article,
          onTap: () => onTap(article),
          onFavorite: () => onFavorite(article),
        );
    if (!wide) {
      return Column(children: [for (final article in articles) row(article)]);
    }
    return Column(
      children: [
        for (var i = 0; i < articles.length; i += 2)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: row(articles[i])),
                Container(
                  width: 1,
                  margin: const EdgeInsets.symmetric(horizontal: 22),
                  color: VerlaColors.linha,
                ),
                Expanded(
                  child: i + 1 < articles.length
                      ? row(articles[i + 1])
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
