import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../article_widgets.dart';
import '../widgets.dart';

/// Reading one story: the collected text, my actions (favorite, offline,
/// read), the summary from the collected text only, and the source link.
class ReaderScreen extends StatefulWidget {
  const ReaderScreen({super.key, required this.state, required this.article});

  final AppState state;
  final Article article;

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  late Article _article = widget.article;
  String? _summary;
  String? _summaryError;
  bool _summarizing = false;

  @override
  void initState() {
    super.initState();
    _loadFull();
  }

  Future<void> _loadFull() async {
    try {
      final full = await widget.state.loadArticle(_article.id);
      if (mounted) setState(() => _article = full);
      if (!full.read) {
        final updated =
            await widget.state.setArticleState(full.id, read: true);
        if (mounted) setState(() => _article = updated);
        await widget.state.loadEdition();
      }
    } on Exception {
      // I keep the edition version; the summary/source actions still work.
    }
  }

  Future<void> _toggle({bool? favorite, bool? read, bool? offline}) async {
    try {
      final updated = await widget.state.setArticleState(
        _article.id, favorite: favorite, read: read, offline: offline,
      );
      if (mounted) setState(() => _article = updated);
      await widget.state.loadEdition();
      await widget.state.loadSaved();
    } on Exception catch (error) {
      if (mounted) showToast(context, errorMessage(context, error), error: true);
    }
  }

  Future<void> _summarize() async {
    setState(() {
      _summarizing = true;
      _summaryError = null;
    });
    try {
      final res =
          await widget.state.api.post('/api/articles/${_article.id}/summary');
      if (mounted) setState(() => _summary = res['summary'] as String?);
    } on Exception catch (error) {
      if (mounted) {
        setState(() => _summaryError = errorMessage(context, error));
      }
    } finally {
      if (mounted) setState(() => _summarizing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final paragraphs = (_article.content.isNotEmpty
            ? _article.content
            : _article.summary)
        .split('\n\n')
        .where((p) => p.trim().isNotEmpty)
        .toList();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: VerlaColors.superficie,
        surfaceTintColor: Colors.transparent,
        title: Text(_article.sourceName,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            tooltip: _article.favorite ? l10n.unfavorite : l10n.favorite,
            icon: Icon(
              _article.favorite ? Icons.star : Icons.star_border,
              color: _article.favorite
                  ? VerlaColors.acento
                  : VerlaColors.tintaSecundaria,
            ),
            onPressed: () => _toggle(favorite: !_article.favorite),
          ),
          IconButton(
            tooltip: _article.offline ? l10n.savedOffline : l10n.saveOffline,
            icon: Icon(
              _article.offline
                  ? Icons.download_done
                  : Icons.download_outlined,
              color: _article.offline
                  ? VerlaColors.ok
                  : VerlaColors.tintaSecundaria,
            ),
            onPressed: () => _toggle(offline: !_article.offline),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    EditionRule(
                      marker: _article.topic.isEmpty
                          ? _article.sourceName
                          : _article.topic,
                    ),
                    const SizedBox(height: 18),
                    Text(
                      _article.title,
                      style: const TextStyle(
                        fontSize: 26, height: 1.18,
                        fontWeight: FontWeight.w800,
                        color: VerlaColors.tinta,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        PhotoAvatar(
                          photo: _article.sourceLogo,
                          name: _article.sourceName, size: 26,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${_article.sourceName}'
                            '${_article.author.isEmpty ? '' : ' · ${l10n.byAuthor(_article.author)}'}'
                            ' · ${relativeTime(context, _article.publishedAt)}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                    if (_article.imageUrl.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(7),
                        child: Image.network(
                          _article.imageUrl, width: double.infinity,
                          height: 300, fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const SizedBox.shrink(),
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          onPressed: _summarizing ? null : _summarize,
                          icon: const Icon(Icons.summarize_outlined, size: 17),
                          label: Text(
                              _summarizing ? l10n.loading : l10n.summarize),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => launchUrl(
                            Uri.parse(_article.url),
                            mode: LaunchMode.externalApplication,
                          ),
                          icon: const Icon(Icons.open_in_new, size: 16),
                          label: Text(l10n.openOriginal),
                        ),
                        TextButton.icon(
                          onPressed: () => _toggle(read: !_article.read),
                          icon: Icon(
                            _article.read
                                ? Icons.markunread_outlined
                                : Icons.done_all,
                            size: 17,
                          ),
                          label: Text(
                              _article.read ? l10n.markUnread : l10n.markRead),
                        ),
                      ],
                    ),
                    if (_summaryError != null) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: VerlaColors.superficie,
                          border: Border.all(color: VerlaColors.linha),
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.info_outline,
                                size: 18, color: VerlaColors.aviso),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Text(_summaryError!,
                                  style: const TextStyle(fontSize: 13.5, height: 1.45)),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (_summary != null) ...[
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: VerlaColors.superficie,
                          border: Border.all(color: VerlaColors.linha),
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            MarkerTab(
                                label: l10n.summaryTitle,
                                icon: Icons.summarize_outlined),
                            const SizedBox(height: 10),
                            Text(_summary!,
                                style: const TextStyle(
                                    fontSize: 14, height: 1.55)),
                            const SizedBox(height: 10),
                            TextButton.icon(
                              onPressed: () => launchUrl(
                                Uri.parse(_article.url),
                                mode: LaunchMode.externalApplication,
                              ),
                              icon: const Icon(Icons.link, size: 16),
                              label: Text(
                                  l10n.summarySource(_article.sourceName)),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 22),
                    for (final paragraph in paragraphs) ...[
                      Text(
                        paragraph.trim(),
                        style: const TextStyle(
                          fontSize: 15, height: 1.65,
                          color: VerlaColors.tinta,
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                    const SizedBox(height: 6),
                    const EditionRule(),
                    const SizedBox(height: 12),
                    TextButton.icon(
                      onPressed: () => launchUrl(
                        Uri.parse(_article.url),
                        mode: LaunchMode.externalApplication,
                      ),
                      icon: const Icon(Icons.open_in_new, size: 16),
                      label: Text('${l10n.openOriginal} — ${_article.url}'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
