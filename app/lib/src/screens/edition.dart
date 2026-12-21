import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../article_widgets.dart';
import '../widgets.dart';
import 'reader.dart';

/// The river of the day: one column of stories under the edition header.
/// The scope (whole edition, pasta, topic or source) comes from the
/// sources column; the reader opens beside it on wide screens.
class EditionScreen extends StatefulWidget {
  const EditionScreen({super.key, required this.state});

  final AppState state;

  @override
  State<EditionScreen> createState() => _EditionScreenState();
}

class _EditionScreenState extends State<EditionScreen> {
  bool _collecting = false;
  bool _marking = false;
  String _search = '';
  bool _unreadOnly = false;
  int _cursor = -1;
  final _searchFocus = FocusNode();
  final _riverFocus = FocusNode();

  @override
  void dispose() {
    _searchFocus.dispose();
    _riverFocus.dispose();
    super.dispose();
  }

  List<Article> get _visible {
    final state = widget.state;
    final list = state.scope.isEdition
        ? <Article>[
            if (state.edition?.lead != null) state.edition!.lead!,
            for (final section in state.edition?.sections ?? <EditionSection>[]) ...section.articles,
          ]
        : (state.scopeArticles ?? const <Article>[]);
    return list.where(_matches).toList();
  }

  bool _matches(Article article) =>
      (!_unreadOnly || !article.read) &&
      (_search.isEmpty ||
          article.title.toLowerCase().contains(_search.toLowerCase()) ||
          article.sourceName.toLowerCase().contains(_search.toLowerCase()));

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
    final wide = MediaQuery.sizeOf(context).width >= 1200;
    setState(() {
      _cursor = _visible.indexWhere((a) => a.id == article.id);
    });
    if (wide) {
      widget.state.openReader(article);
    } else {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ReaderScreen(state: widget.state, article: article),
        ),
      );
    }
  }

  Future<void> _refreshAfterState() async {
    if (widget.state.scope.isEdition) {
      await widget.state.loadEdition();
    } else {
      await widget.state.reloadScope();
    }
  }

  Future<void> _toggleFavorite(Article article) async {
    try {
      await widget.state.setArticleState(article.id, favorite: !article.favorite);
      await _refreshAfterState();
    } on Exception catch (error) {
      if (mounted) showToast(context, errorMessage(context, error), error: true);
    }
  }

  Future<void> _toggleRead(Article article) async {
    try {
      await widget.state.setArticleState(article.id, read: !article.read);
      await _refreshAfterState();
    } on Exception catch (error) {
      if (mounted) showToast(context, errorMessage(context, error), error: true);
    }
  }

  Future<void> _markAllRead() async {
    final l10n = AppLocalizations.of(context);
    if (_visible.isEmpty) return;
    setState(() => _marking = true);
    try {
      final ids = await widget.state.markAllRead();
      if (mounted) {
        showToast(context, l10n.markedAllRead, actionLabel: l10n.undo,
            onAction: () async {
          try {
            await widget.state.undoReadAll(ids);
            await _refreshAfterState();
          } on Exception catch (error) {
            if (context.mounted) {
              showToast(context, errorMessage(context, error), error: true);
            }
          }
        });
      }
    } on Exception catch (error) {
      if (mounted) showToast(context, errorMessage(context, error), error: true);
    } finally {
      if (mounted) setState(() => _marking = false);
    }
  }

  void _moveCursor(int delta) {
    final visible = _visible;
    if (visible.isEmpty) return;
    var next = _cursor + delta;
    if (next < 0) next = 0;
    if (next >= visible.length) next = visible.length - 1;
    setState(() => _cursor = next);
    widget.state.openReader(visible[next]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        final state = widget.state;
        final locale = Localizations.localeOf(context).toString();
        final today = DateFormat.yMMMMEEEEd(locale).format(DateTime.now());
        final visible = _visible;
        final showReader = MediaQuery.sizeOf(context).width >= 1200 && state.reading != null;
        final scoped = !state.scope.isEdition;

        final header = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        scoped ? state.scope.label : l10n.editionTitle,
                        style: Theme.of(context).textTheme.headlineLarge,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        scoped ? l10n.scopeSubtitle : today,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: l10n.markAllRead,
                  onPressed: _marking || visible.isEmpty ? null : _markAllRead,
                  icon: const Icon(Icons.done_all, size: 20),
                ),
                FilledButton.icon(
                  onPressed: _collecting ? null : _collect,
                  icon: const Icon(Icons.sync, size: 17),
                  label: Text(_collecting ? l10n.collecting : l10n.collectNow),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (!scoped && state.edition != null) ...[
              Row(
                children: [
                  if (state.edition!.unread > 0) ...[
                    InkWell(
                      onTap: () => setState(() => _unreadOnly = !_unreadOnly),
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        height: 32,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _unreadOnly ? NaliraColors.acento : NaliraColors.leitura,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: _unreadOnly ? NaliraColors.acento : NaliraColors.linha,
                          ),
                        ),
                        child: Text(
                          l10n.unreadCount(state.edition!.unread),
                          style: TextStyle(
                            fontFamily: 'Mulish',
                            fontWeight: FontWeight.w600,
                            fontSize: 12.5,
                            color: _unreadOnly ? NaliraColors.leitura : NaliraColors.tinta,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Text(l10n.sourcesCount(state.edition!.sources),
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
              const SizedBox(height: 12),
            ],
            if (state.editionFromCache && !scoped) ...[
              Row(
                children: [
                  const Icon(Icons.cloud_off_outlined, size: 16, color: NaliraColors.aviso),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(l10n.offlineBanner,
                        style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: NaliraColors.aviso)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              focusNode: _searchFocus,
              onChanged: (value) => setState(() => _search = value),
              style: const TextStyle(fontFamily: 'Mulish', fontSize: 14),
              decoration: InputDecoration(
                labelText: l10n.searchStories,
                prefixIcon: const Icon(Icons.search, size: 19),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
          ],
        );

        final List<Widget> rows;
        if (scoped && state.scopeArticles == null) {
          rows = [const Padding(padding: EdgeInsets.symmetric(vertical: 40), child: CircularProgressIndicator())];
        } else if (visible.isEmpty) {
          rows = [
            EmptyState(
              title: l10n.editionEmptyTitle,
              body: l10n.editionEmptyBody,
              actionLabel: l10n.collectNow,
              onAction: _collect,
            ),
          ];
        } else {
          rows = _buildRows(visible);
        }

        return CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.slash): () => _searchFocus.requestFocus(),
            const SingleActivator(LogicalKeyboardKey.keyJ): () => _moveCursor(1),
            const SingleActivator(LogicalKeyboardKey.keyK): () => _moveCursor(-1),
            const SingleActivator(LogicalKeyboardKey.enter): () {
              if (_cursor >= 0 && _cursor < visible.length) _open(visible[_cursor]);
            },
            const SingleActivator(LogicalKeyboardKey.keyM): () {
              if (_cursor >= 0 && _cursor < visible.length) _toggleRead(visible[_cursor]);
            },
            const SingleActivator(LogicalKeyboardKey.keyF): () {
              if (_cursor >= 0 && _cursor < visible.length) _toggleFavorite(visible[_cursor]);
            },
            const SingleActivator(LogicalKeyboardKey.keyD): () => _markAllRead(),
            const SingleActivator(LogicalKeyboardKey.keyR): () => _collect(),
          },
          child: Focus(
            focusNode: _riverFocus,
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: showReader ? 640 : 880),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
                  children: [header, ...rows],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  List<Widget> _buildRows(List<Article> visible) {
    final l10n = AppLocalizations.of(context);
    final state = widget.state;
    final edition = state.edition;
    final children = <Widget>[];
    var previousTopic = '';
    for (var index = 0; index < visible.length; index += 1) {
      final article = visible[index];
      final isLead = state.scope.isEdition &&
          edition?.lead != null &&
          article.id == edition!.lead!.id;
      if (isLead) {
        children.add(const SizedBox(height: 6));
        children.add(MarkerTab(label: l10n.editionLead));
        children.add(const SizedBox(height: 6));
      } else if (article.topic != previousTopic && state.scope.isEdition) {
        children.add(const SizedBox(height: 20));
        children.add(MarkerTab(label: article.topic));
        children.add(const SizedBox(height: 2));
      }
      previousTopic = article.topic;
      children.add(ArticleRow(
        article: article,
        selected: index == _cursor,
        onTap: () => _open(article),
        onFavorite: () => _toggleFavorite(article),
      ));
    }
    return children;
  }
}
