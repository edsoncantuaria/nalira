import 'dart:async';

import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../article_widgets.dart';
import '../widgets.dart';
import 'reader.dart';

/// Search across the collected stories, with chips for topic, source and
/// unread. Opens beside the river on wide screens, stacked on the phone.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, required this.state});

  final AppState state;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _query = TextEditingController();
  Timer? _debounce;
  String _topic = '';
  String _sourceId = '';
  bool _unreadOnly = false;
  bool _busy = false;
  List<Article> _results = [];

  @override
  void dispose() {
    _query.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _scheduleSearch() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), _runSearch);
  }

  Future<void> _runSearch() async {
    final text = _query.text.trim();
    if (text.isEmpty) {
      setState(() => _results = []);
      return;
    }
    setState(() => _busy = true);
    try {
      final results = await widget.state.searchArticles(
        text,
        topic: _topic,
        sourceId: _sourceId,
        unreadOnly: _unreadOnly,
      );
      if (mounted) setState(() => _results = results);
    } on Exception catch (error) {
      if (mounted) showToast(context, errorMessage(context, error), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _open(Article article) {
    if (MediaQuery.sizeOf(context).width >= 1200) {
      widget.state.openReader(article);
    } else {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ReaderScreen(state: widget.state, article: article),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = widget.state;
    final topics = state.sources.map((s) => s.topic).where((t) => t.isNotEmpty).toSet().toList()..sort();
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width >= 1200 && state.reading != null
                    ? 640
                    : 880),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
              children: [
                Text(l10n.searchTitle,
                    style: Theme.of(context).textTheme.headlineLarge),
                const SizedBox(height: 3),
                Text(l10n.searchSub, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 14),
                TextField(
                  controller: _query,
                  onChanged: (_) => _scheduleSearch(),
                  onSubmitted: (_) => _runSearch(),
                  style: const TextStyle(fontFamily: 'Mulish', fontSize: 14),
                  decoration: InputDecoration(
                    labelText: l10n.searchStories,
                    prefixIcon: const Icon(Icons.search, size: 19),
                    suffixIcon: _busy
                        ? const Padding(
                            padding: EdgeInsets.all(10),
                            child: SizedBox(
                                width: 18, height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2)),
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _FilterChip(
                      label: l10n.filterUnread,
                      selected: _unreadOnly,
                      onTap: () {
                        setState(() => _unreadOnly = !_unreadOnly);
                        _scheduleSearch();
                      },
                    ),
                    _FilterChip(
                      label: _topic.isEmpty ? l10n.filterTopic : _topic,
                      selected: _topic.isNotEmpty,
                      onTap: () async {
                        final picked = await pickOption<String>(
                          context,
                          title: l10n.filterTopic,
                          current: _topic,
                          options: [
                            (value: '', label: l10n.filterAll, icon: null),
                            for (final topic in topics)
                              (value: topic, label: topic, icon: null),
                          ],
                        );
                        if (picked == null) return;
                        setState(() => _topic = picked);
                        _scheduleSearch();
                      },
                    ),
                    _FilterChip(
                      label: _sourceId.isEmpty
                          ? l10n.filterSource
                          : state.sources
                              .where((s) => s.id == _sourceId)
                              .map((s) => s.name)
                              .firstOrNull ?? l10n.filterSource,
                      selected: _sourceId.isNotEmpty,
                      onTap: () async {
                        final picked = await pickOption<String>(
                          context,
                          title: l10n.filterSource,
                          current: _sourceId,
                          options: [
                            (value: '', label: l10n.filterAll, icon: null),
                            for (final source in state.sources)
                              (value: source.id, label: source.name,
                                  icon: Icons.rss_feed),
                          ],
                        );
                        if (picked == null) return;
                        setState(() => _sourceId = picked);
                        _scheduleSearch();
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (_query.text.trim().isNotEmpty)
                  Text(
                    l10n.searchResults(_results.length),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                if (_query.text.trim().isNotEmpty && _results.isEmpty && !_busy)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 30),
                    child: Text(l10n.searchEmpty,
                        style: Theme.of(context).textTheme.bodyMedium),
                  ),
                for (final article in _results)
                  ArticleRow(
                    article: article,
                    onTap: () => _open(article),
                    onFavorite: () async {
                      try {
                        await widget.state.setArticleState(article.id,
                            favorite: !article.favorite);
                        await _runSearch();
                      } on Exception catch (error) {
                        if (mounted) {
                          showToast(context, errorMessage(context, error),
                              error: true);
                        }
                      }
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? NaliraColors.acento : NaliraColors.leitura,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: selected ? NaliraColors.acento : NaliraColors.linha,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Mulish',
                fontWeight: FontWeight.w600,
                fontSize: 12.5,
                color: selected ? NaliraColors.leitura : NaliraColors.tinta,
              ),
            ),
            const SizedBox(width: 5),
            Icon(
              selected ? Icons.close : Icons.expand_more,
              size: 14,
              color: selected ? NaliraColors.leitura : NaliraColors.tintaSecundaria,
            ),
          ],
        ),
      ),
    );
  }
}
