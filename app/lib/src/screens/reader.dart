import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../article_widgets.dart';
import '../widgets.dart';

/// Clean reading of one story: the collected text in Lora, the actions
/// (favorite, offline, read), the summary from the collected text only,
/// always with the source link. Embeds in the side pane on wide screens
/// and fills the screen on the phone.
class ReaderView extends StatefulWidget {
  const ReaderView({
    super.key,
    required this.state,
    required this.article,
    this.onClose,
  });

  final AppState state;
  final Article article;
  final VoidCallback? onClose;

  @override
  State<ReaderView> createState() => _ReaderViewState();
}

class _ReaderViewState extends State<ReaderView> {
  late Article _article = widget.article;
  String? _summary;
  String? _summaryError;
  bool _summarizing = false;

  @override
  void initState() {
    super.initState();
    _loadFull();
  }

  @override
  void didUpdateWidget(covariant ReaderView old) {
    super.didUpdateWidget(old);
    if (old.article.id != widget.article.id) {
      _article = widget.article;
      _summary = null;
      _summaryError = null;
      _loadFull();
    }
  }

  Future<void> _loadFull() async {
    try {
      final full = await widget.state.loadArticle(_article.id);
      if (mounted) setState(() => _article = full);
      if (!full.read) {
        final updated = await widget.state.setArticleState(full.id, read: true);
        if (mounted) setState(() => _article = updated);
      }
    } on Exception {
      // Offline: the river version is enough to read what was collected.
    }
  }

  Future<void> _toggle({bool? favorite, bool? read, bool? offline}) async {
    try {
      final updated = await widget.state.setArticleState(
        _article.id, favorite: favorite, read: read, offline: offline,
      );
      if (mounted) setState(() => _article = updated);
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
    return Container(
      color: NaliraColors.leitura,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
            child: Row(
              children: [
                if (widget.onClose != null)
                  IconButton(
                    tooltip: l10n.closeReading,
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: widget.onClose,
                  )
                else
                  BackButton(),
                const Spacer(),
                IconButton(
                  tooltip: _article.favorite ? l10n.unfavorite : l10n.favorite,
                  icon: Icon(
                    _article.favorite ? Icons.star : Icons.star_border,
                    size: 20,
                    color: _article.favorite
                        ? NaliraColors.acento
                        : NaliraColors.tintaSecundaria,
                  ),
                  onPressed: () => _toggle(favorite: !_article.favorite),
                ),
                IconButton(
                  tooltip: _article.offline ? l10n.savedOffline : l10n.saveOffline,
                  icon: Icon(
                    _article.offline ? Icons.download_done : Icons.download_outlined,
                    size: 20,
                    color: _article.offline ? NaliraColors.ok : NaliraColors.tintaSecundaria,
                  ),
                  onPressed: () => _toggle(offline: !_article.offline),
                ),
                IconButton(
                  tooltip: _article.read ? l10n.markUnread : l10n.markRead,
                  icon: Icon(
                    _article.read ? Icons.markunread_outlined : Icons.done_all,
                    size: 20,
                    color: NaliraColors.tintaSecundaria,
                  ),
                  onPressed: () => _toggle(read: !_article.read),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 36),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      MarkerTab(
                        label: _article.topic.isEmpty
                            ? _article.sourceName
                            : _article.topic,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        _article.title,
                        style: const TextStyle(
                          fontFamily: 'Lora',
                          fontSize: 22, height: 1.3,
                          fontWeight: FontWeight.w600,
                          color: NaliraColors.tinta,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          PhotoAvatar(
                            photo: _article.sourceLogo,
                            name: _article.sourceName, size: 24,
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
                          borderRadius: BorderRadius.circular(6),
                          child: Image.network(
                            _article.imageUrl, width: double.infinity,
                            height: 280, fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const SizedBox.shrink(),
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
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
                        ],
                      ),
                      if (_summaryError != null) ...[
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: NaliraColors.leitura,
                            border: Border.all(color: NaliraColors.linha),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.info_outline,
                                  size: 18, color: NaliraColors.aviso),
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
                            color: NaliraColors.acentoSuave,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: NaliraColors.acento.withValues(alpha: 0.35)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              MarkerTab(label: l10n.summaryTitle),
                              const SizedBox(height: 10),
                              Text(_summary!,
                                  style: const TextStyle(
                                      fontFamily: 'Mulish',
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
                            fontFamily: 'Lora',
                            fontSize: 15.5, height: 1.7,
                            fontWeight: FontWeight.w500,
                            color: NaliraColors.tinta,
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                      const SizedBox(height: 8),
                      const Divider(height: 1),
                      const SizedBox(height: 12),
                      TextButton.icon(
                        onPressed: () => launchUrl(
                          Uri.parse(_article.url),
                          mode: LaunchMode.externalApplication,
                        ),
                        icon: const Icon(Icons.open_in_new, size: 16),
                        label: Expanded(
                          child: Text(
                            '${l10n.openOriginal} — ${_article.url}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Full-screen reading (phone / narrow desktop).
class ReaderScreen extends StatelessWidget {
  const ReaderScreen({super.key, required this.state, required this.article});

  final AppState state;
  final Article article;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NaliraColors.leitura,
      body: SafeArea(
        child: ReaderView(state: state, article: article),
      ),
    );
  }
}
