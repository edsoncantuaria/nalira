import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../article_widgets.dart';
import '../widgets.dart';

/// My sources as a structured table-like list, with real feed validation
/// before saving and a logo photo per source.
class SourcesScreen extends StatefulWidget {
  const SourcesScreen({super.key, required this.state});

  final AppState state;

  @override
  State<SourcesScreen> createState() => _SourcesScreenState();
}

class _SourcesScreenState extends State<SourcesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await widget.state.loadSources();
      } on Exception {
        // The list stays empty and I can retry by adding a source.
      }
    });
  }

  Future<void> _addSuggested(SuggestedSource suggested) async {
    try {
      await widget.state.api.post('/api/sources', {
        'feedUrl': suggested.feedUrl,
        'name': suggested.name,
        'topic': suggested.topic,
      });
      await widget.state.loadSources();
      await widget.state.loadEdition();
      if (mounted) showToast(context, AppLocalizations.of(context).saved);
    } on Exception catch (error) {
      if (mounted) showToast(context, errorMessage(context, error), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        final added = widget.state.sources.map((s) => s.feedUrl).toSet();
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
                          Text(l10n.sourcesTitle,
                              style:
                                  Theme.of(context).textTheme.headlineLarge),
                          const SizedBox(height: 3),
                          Text(l10n.sourcesSub,
                              style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              SourceFormScreen(state: widget.state),
                        ),
                      ),
                      icon: const Icon(Icons.add, size: 17),
                      label: Text(l10n.addSource),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                EditionRule(
                    marker: l10n.sourcesCount(widget.state.sources.length)),
                const SizedBox(height: 10),
                if (widget.state.sources.isEmpty)
                  EmptyState(
                    title: l10n.editionEmptyTitle,
                    body: l10n.editionEmptyBody,
                  )
                else
                  for (final source in widget.state.sources)
                    _SourceRow(state: widget.state, source: source),
                const SizedBox(height: 26),
                MarkerTab(label: l10n.suggested, icon: Icons.rss_feed),
                const SizedBox(height: 6),
                for (final suggested in widget.state.suggested)
                  if (!added.contains(suggested.feedUrl))
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: const BoxDecoration(
                        border: Border(
                            bottom: BorderSide(color: VerlaColors.linha)),
                      ),
                      child: Row(
                        children: [
                          PhotoAvatar(
                              photo: '', name: suggested.name, size: 34),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(suggested.name,
                                    style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700)),
                                Text(
                                  '${suggested.topic} · ${suggested.feedUrl}',
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          OutlinedButton(
                            onPressed: () => _addSuggested(suggested),
                            child: Text(l10n.addSource),
                          ),
                        ],
                      ),
                    ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SourceRow extends StatelessWidget {
  const _SourceRow({required this.state, required this.source});

  final AppState state;
  final Source source;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lastFetch = source.lastFetchAt == null
        ? l10n.neverCollected
        : '${l10n.lastCollect}: '
            '${relativeTime(context, DateTime.parse(source.lastFetchAt!))}';
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: VerlaColors.linha)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PhotoAvatar(photo: source.logo, name: source.name, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(source.name,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 14.5, fontWeight: FontWeight.w700)),
                    ),
                    if (source.topic.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      MarkerTab(label: source.topic),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  '${l10n.articlesInSource(source.articleCount)} · $lastFetch',
                  style: tabular.merge(Theme.of(context).textTheme.bodySmall),
                ),
                Text(source.feedUrl,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall),
                if (source.lastError.isNotEmpty)
                  Row(
                    children: [
                      const Icon(Icons.error_outline,
                          size: 14, color: VerlaColors.erro),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(source.lastError,
                            style: const TextStyle(
                                fontSize: 12, color: VerlaColors.erro)),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          IconButton(
            tooltip: l10n.collectNow,
            icon: const Icon(Icons.sync, size: 19),
            onPressed: () async {
              try {
                final res =
                    await state.api.post('/api/sources/${source.id}/collect');
                await state.loadSources();
                await state.loadEdition();
                if (context.mounted) {
                  showToast(context,
                      l10n.collectedNew((res['inserted'] as num).toInt()));
                }
              } on Exception catch (error) {
                if (context.mounted) {
                  showToast(context, errorMessage(context, error),
                      error: true);
                }
              }
            },
          ),
          IconButton(
            tooltip: l10n.editSource,
            icon: const Icon(Icons.edit_outlined, size: 19),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    SourceFormScreen(state: state, source: source),
              ),
            ),
          ),
          IconButton(
            tooltip: l10n.deleteSource,
            icon: const Icon(Icons.delete_outline, size: 19),
            onPressed: () async {
              final confirmed = await confirmModal(
                context,
                title: l10n.deleteSource,
                body: l10n.deleteSourceConfirm,
                confirmLabel: l10n.deleteSource,
                destructive: true,
              );
              if (!confirmed) return;
              try {
                await state.api.delete('/api/sources/${source.id}');
                await state.loadSources();
                await state.loadEdition();
              } on Exception catch (error) {
                if (context.mounted) {
                  showToast(context, errorMessage(context, error),
                      error: true);
                }
              }
            },
          ),
        ],
      ),
    );
  }
}

class SourceFormScreen extends StatefulWidget {
  const SourceFormScreen({super.key, required this.state, this.source});

  final AppState state;
  final Source? source;

  @override
  State<SourceFormScreen> createState() => _SourceFormScreenState();
}

class _SourceFormScreenState extends State<SourceFormScreen> {
  late final _feedUrl =
      TextEditingController(text: widget.source?.feedUrl ?? '');
  late final _name = TextEditingController(text: widget.source?.name ?? '');
  late final _topic = TextEditingController(text: widget.source?.topic ?? '');
  late String _logo = widget.source?.logo ?? '';
  String? _validation;
  bool _valid = false;
  bool _busy = false;

  bool get _editing => widget.source != null;

  @override
  void dispose() {
    _feedUrl.dispose();
    _name.dispose();
    _topic.dispose();
    super.dispose();
  }

  Future<void> _validate() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final res = await widget.state.api.post('/api/sources/validate', {
        'feedUrl': _feedUrl.text.trim(),
      });
      setState(() {
        _valid = true;
        _validation = l10n.feedValid(
          (res['itemCount'] as num).toInt(),
          res['latestTitle'] as String? ?? '',
        );
        if (_name.text.trim().isEmpty) {
          _name.text = res['name'] as String? ?? '';
        }
        if (_logo.isEmpty) _logo = res['logoUrl'] as String? ?? '';
      });
    } on Exception catch (error) {
      setState(() {
        _valid = false;
        _validation = errorMessage(context, error);
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      if (_editing) {
        await widget.state.api.patch('/api/sources/${widget.source!.id}', {
          'name': _name.text.trim(),
          'topic': _topic.text.trim(),
          'logo': _logo,
        });
      } else {
        await widget.state.api.post('/api/sources', {
          'feedUrl': _feedUrl.text.trim(),
          'name': _name.text.trim(),
          'topic': _topic.text.trim(),
          if (_logo.startsWith('data:')) 'logo': _logo,
        });
      }
      await widget.state.loadSources();
      await widget.state.loadEdition();
      if (mounted) {
        showToast(context, l10n.saved);
        Navigator.of(context).pop();
      }
    } on Exception catch (error) {
      if (mounted) showToast(context, errorMessage(context, error), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: VerlaColors.superficie,
        surfaceTintColor: Colors.transparent,
        title: Text(_editing ? l10n.editSource : l10n.addSource,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const EditionRule(),
                    const SizedBox(height: 20),
                    VerlaField(
                      controller: _feedUrl, label: l10n.feedUrl,
                      keyboardType: TextInputType.url,
                    ),
                    const SizedBox(height: 12),
                    if (!_editing)
                      OutlinedButton.icon(
                        onPressed: _busy ? null : _validate,
                        icon: const Icon(Icons.fact_check_outlined, size: 17),
                        label: Text(l10n.validate),
                      ),
                    if (_validation != null) ...[
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            _valid
                                ? Icons.check_circle_outline
                                : Icons.error_outline,
                            size: 18,
                            color: _valid ? VerlaColors.ok : VerlaColors.erro,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(_validation!,
                                style: const TextStyle(
                                    fontSize: 13.5, height: 1.45)),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 18),
                    VerlaField(controller: _name, label: l10n.sourceName),
                    const SizedBox(height: 14),
                    VerlaField(controller: _topic, label: l10n.sourceTopic),
                    const SizedBox(height: 18),
                    PhotoField(
                      photo: _logo,
                      name: _name.text.isEmpty ? 'V' : _name.text,
                      label: l10n.logo,
                      onChanged: (value) => setState(() => _logo = value),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _busy ? null : _save,
                        child: Text(_busy ? l10n.loading : l10n.saveSource),
                      ),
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
