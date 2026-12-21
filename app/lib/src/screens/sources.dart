import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../article_widgets.dart';
import '../download.dart';
import '../widgets.dart';
import 'topics.dart';

/// Sources management: pastas, followed topics, my sources with real
/// feed validation, and OPML import/export. The phone reaches this
/// screen from the bottom bar; on the web the indigo column mirrors the
/// same tree for navigation.
class SourcesScreen extends StatefulWidget {
  const SourcesScreen({super.key, required this.state});

  final AppState state;

  @override
  State<SourcesScreen> createState() => _SourcesScreenState();
}

class _SourcesScreenState extends State<SourcesScreen> {
  bool _showSuggested = false;
  final _selectedSuggested = <String>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await widget.state.loadSources();
        await widget.state.loadFolders();
        await widget.state.loadTopics();
      } on Exception {
        // The list stays empty and I can retry by adding a source.
      }
    });
  }

  Future<void> _addSelected() async {
    final l10n = AppLocalizations.of(context);
    final selected = widget.state.suggested
        .where((s) => _selectedSuggested.contains(s.feedUrl))
        .toList();
    if (selected.isEmpty) return;
    try {
      for (final suggested in selected) {
        await widget.state.api.post('/api/sources', {
          'feedUrl': suggested.feedUrl,
          'name': suggested.name,
          'topic': suggested.topic,
        });
      }
      await widget.state.loadSources();
      await widget.state.loadEdition();
      await widget.state.loadFolders();
      if (mounted) {
        setState(() => _selectedSuggested.clear());
        showToast(context, l10n.saved);
      }
    } on Exception catch (error) {
      if (mounted) showToast(context, errorMessage(context, error), error: true);
    }
  }

  Future<void> _exportOpml() async {
    final l10n = AppLocalizations.of(context);
    try {
      final xml = await widget.state.exportOpml();
      final saved = await downloadFile('nalira-fontes.opml', xml,
          mime: 'text/x-opml');
      if (mounted) showToast(context, l10n.opmlExported(saved ?? 'nalira-fontes.opml'));
    } on Exception catch (error) {
      if (mounted) showToast(context, errorMessage(context, error), error: true);
    }
  }

  Future<void> _importOpml({String? picked}) async {
    final l10n = AppLocalizations.of(context);
    String? xml = picked;
    try {
      xml ??= await pickTextFile();
      if (xml == null || xml.isEmpty) {
        xml = await _askOpmlPaste();
        if (xml == null || xml.isEmpty) return;
      }
      final res = await widget.state.importOpml(xml);
      if (mounted) {
        showToast(context, l10n.opmlImported(res.imported, res.duplicated),
            error: res.imported == 0 && res.failed.isNotEmpty);
      }
    } on Exception catch (error) {
      if (mounted) showToast(context, errorMessage(context, error), error: true);
    }
  }

  /// Own paste field for the OPML content (works without a file picker).
  Future<String?> _askOpmlPaste() {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: NaliraColors.leitura,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 22, 24, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.opmlPasteTitle,
                    style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 8),
                Text(l10n.opmlPasteBody,
                    style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 14),
                TextField(
                  controller: controller,
                  maxLines: 6,
                  style: const TextStyle(fontFamily: 'Mulish', fontSize: 12.5),
                  decoration: InputDecoration(
                    hintText: '<?xml version="1.0"?>…',
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(l10n.cancel),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () => Navigator.pop(context, controller.text),
                      child: Text(l10n.opmlImport),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        final state = widget.state;
        final added = state.sources.map((s) => s.feedUrl).toSet();
        final available =
            state.suggested.where((s) => !added.contains(s.feedUrl)).toList();
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 880),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.sourcesTitle,
                              style: Theme.of(context).textTheme.headlineLarge),
                          const SizedBox(height: 3),
                          Text(l10n.sourcesSub,
                              style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: () => showSourceForm(context, state),
                      icon: const Icon(Icons.add, size: 17),
                      label: Text(l10n.addSource),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _exportOpml,
                      icon: const Icon(Icons.file_download_outlined, size: 18),
                      label: Text(l10n.opmlExport),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _importOpml(),
                      icon: const Icon(Icons.file_upload_outlined, size: 18),
                      label: Text(l10n.opmlImport),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                MarkerTab(label: l10n.folders),
                const SizedBox(height: 8),
                if (state.folders.isEmpty)
                  Text(l10n.foldersEmpty,
                      style: Theme.of(context).textTheme.bodySmall)
                else
                  for (final folder in state.folders)
                    _FolderRow(state: state, folder: folder),
                TextButton.icon(
                  onPressed: () => showFolderForm(context, state),
                  icon: const Icon(Icons.create_new_folder_outlined, size: 18),
                  label: Text(l10n.newFolder),
                ),
                const SizedBox(height: 22),
                const Divider(height: 1),
                const SizedBox(height: 18),
                FollowedTopicsSection(state: state),
                const SizedBox(height: 22),
                const Divider(height: 1),
                const SizedBox(height: 18),
                MarkerTab(label: l10n.mySources),
                const SizedBox(height: 4),
                Text(l10n.sourcesCount(state.sources.length),
                    style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 8),
                if (state.sources.isEmpty)
                  EmptyState(
                    title: l10n.sourcesEmptyTitle,
                    body: l10n.sourcesEmptyBody,
                    actionLabel: l10n.addSource,
                    onAction: () => showSourceForm(context, state),
                  )
                else ...[
                  for (final folder in state.folders) ...[
                    if ((state.sources
                            .where((s) => s.folderId == folder.id))
                        .isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.only(top: 12, bottom: 2),
                        child: Text(
                          folder.name,
                          style: const TextStyle(
                              fontFamily: 'Mulish',
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: NaliraColors.tintaSecundaria),
                        ),
                      ),
                      for (final source in state.sources
                          .where((s) => s.folderId == folder.id))
                        _SourceRow(state: state, source: source),
                    ],
                  ],
                  for (final source in state.sources
                      .where((s) => s.folderId.isEmpty))
                    _SourceRow(state: state, source: source),
                ],
                if (available.isNotEmpty) ...[
                  const SizedBox(height: 26),
                  InkWell(
                    onTap: () =>
                        setState(() => _showSuggested = !_showSuggested),
                    child: Row(
                      children: [
                        MarkerTab(label: l10n.suggested, icon: Icons.rss_feed),
                        const Spacer(),
                        Text(l10n.sourcesCount(available.length),
                            style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(width: 6),
                        Icon(
                          _showSuggested
                              ? Icons.expand_less
                              : Icons.expand_more,
                          size: 18,
                          color: NaliraColors.tintaSecundaria,
                        ),
                      ],
                    ),
                  ),
                  if (_showSuggested) ...[
                    const SizedBox(height: 6),
                    for (final suggested in available)
                      InkWell(
                        onTap: () => setState(() {
                          if (_selectedSuggested
                              .contains(suggested.feedUrl)) {
                            _selectedSuggested.remove(suggested.feedUrl);
                          } else {
                            _selectedSuggested.add(suggested.feedUrl);
                          }
                        }),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: const BoxDecoration(
                            border: Border(
                                bottom:
                                    BorderSide(color: NaliraColors.linha)),
                          ),
                          child: Row(
                            children: [
                              Checkbox(
                                value: _selectedSuggested
                                    .contains(suggested.feedUrl),
                                onChanged: (_) => setState(() {
                                  if (_selectedSuggested
                                      .contains(suggested.feedUrl)) {
                                    _selectedSuggested
                                        .remove(suggested.feedUrl);
                                  } else {
                                    _selectedSuggested
                                        .add(suggested.feedUrl);
                                  }
                                }),
                              ),
                              PhotoAvatar(
                                  photo: '', name: suggested.name, size: 34),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(suggested.name,
                                        style: const TextStyle(
                                            fontFamily: 'Lora',
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w600)),
                                    Text(
                                      '${suggested.topic} · ${suggested.feedUrl}',
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _selectedSuggested.isEmpty
                            ? null
                            : _addSelected,
                        child: Text(l10n.addSelected),
                      ),
                    ),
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

/// Own folder form (create or rename) in a modal.
Future<void> showFolderForm(BuildContext context, AppState state,
    {Folder? folder}) async {
  final l10n = AppLocalizations.of(context);
  final controller = TextEditingController(text: folder?.name ?? '');
  final saved = await confirmNameModal(context,
      folder == null ? l10n.newFolder : l10n.renameFolder, l10n.saveFolder,
      controller: controller);
  if (saved != true) return;
  try {
    if (folder == null) {
      await state.createFolder(controller.text.trim());
    } else {
      await state.renameFolder(folder.id, controller.text.trim());
    }
    if (context.mounted) showToast(context, l10n.saved);
  } on Exception catch (error) {
    if (context.mounted) showToast(context, errorMessage(context, error), error: true);
  }
}

/// Own single-name modal (pastas).
Future<bool> confirmNameModal(
  BuildContext context,
  String title,
  String confirmLabel, {
  required TextEditingController controller,
}) async {
  final l10n = AppLocalizations.of(context);
  return await showDialog<bool>(
    context: context,
    builder: (context) => Dialog(
      backgroundColor: NaliraColors.leitura,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 22, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 14),
              NaliraField(controller: controller, label: l10n.folderName),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: Text(l10n.cancel),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: Text(confirmLabel),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  ) ?? false;
}

class _FolderRow extends StatelessWidget {
  const _FolderRow({required this.state, required this.folder});

  final AppState state;
  final Folder folder;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: NaliraColors.linha)),
      ),
      child: Row(
        children: [
          const Icon(Icons.folder_outlined, size: 18, color: NaliraColors.indigo),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              folder.name,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontFamily: 'Mulish', fontSize: 13.5, fontWeight: FontWeight.w600),
            ),
          ),
          Text(
            l10n.sourcesInFolder(folder.sourceCount),
            style: tabular.merge(Theme.of(context).textTheme.bodySmall),
          ),
          const SizedBox(width: 6),
          IconButton(
            tooltip: l10n.moreActions,
            icon: const Icon(Icons.more_vert, size: 18),
            onPressed: () async {
              final action = await pickOption<String>(
                context,
                title: folder.name,
                options: [
                  (value: 'rename', label: l10n.renameFolder, icon: Icons.edit_outlined),
                  (value: 'delete', label: l10n.deleteFolder, icon: Icons.delete_outline),
                ],
              );
              if (action == null || !context.mounted) return;
              if (action == 'rename') {
                if (context.mounted) {
                  await showFolderForm(context, state, folder: folder);
                }
              } else {
                final confirmed = await confirmModal(
                  context,
                  title: l10n.deleteFolder,
                  body: l10n.deleteFolderConfirm(folder.name),
                  confirmLabel: l10n.delete,
                  destructive: true,
                );
                if (confirmed) {
                  try {
                    await state.deleteFolder(folder.id);
                    if (context.mounted) showToast(context, l10n.folderDeleted);
                  } on Exception catch (error) {
                    if (context.mounted) {
                      showToast(context, errorMessage(context, error), error: true);
                    }
                  }
                }
              }
            },
          ),
        ],
      ),
    );
  }
}

class _SourceRow extends StatelessWidget {
  const _SourceRow({required this.state, required this.source});

  final AppState state;
  final Source source;

  Future<void> _collect(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    try {
      final res = await state.api.post('/api/sources/${source.id}/collect');
      await state.loadSources();
      await state.loadEdition();
      if (context.mounted) {
        showToast(
            context, l10n.collectedNew((res['inserted'] as num).toInt()));
      }
    } on Exception catch (error) {
      if (context.mounted) {
        showToast(context, errorMessage(context, error), error: true);
      }
    }
  }

  Future<void> _moveFolder(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final picked = await pickOption<String>(
      context,
      title: l10n.moveToFolder,
      current: source.folderId.isEmpty ? '' : source.folderId,
      options: [
        (value: '', label: l10n.noFolder, icon: Icons.folder_open),
        for (final folder in state.folders)
          (value: folder.id, label: folder.name, icon: Icons.folder_outlined),
        (value: '__new__', label: l10n.newFolder, icon: Icons.create_new_folder_outlined),
      ],
    );
    if (picked == null || !context.mounted) return;
    if (picked == '__new__') {
      await showFolderForm(context, state);
      if (state.folders.isEmpty || !context.mounted) return;
      final second = await pickOption<String>(
        context,
        title: l10n.moveToFolder,
        current: source.folderId,
        options: [
          (value: '', label: l10n.noFolder, icon: Icons.folder_open),
          for (final folder in state.folders)
            (value: folder.id, label: folder.name, icon: Icons.folder_outlined),
        ],
      );
      if (second == null) return;
      try {
        await state.setSourceFolder(source.id, second);
      } on Exception catch (error) {
        if (context.mounted) {
          showToast(context, errorMessage(context, error), error: true);
        }
      }
      return;
    }
    try {
      await state.setSourceFolder(source.id, picked);
    } on Exception catch (error) {
      if (context.mounted) {
        showToast(context, errorMessage(context, error), error: true);
      }
    }
  }

  Future<void> _delete(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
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
      await state.loadFolders();
      await state.loadEdition();
      if (context.mounted) showToast(context, l10n.sourceDeleted);
    } on Exception catch (error) {
      if (context.mounted) {
        showToast(context, errorMessage(context, error), error: true);
      }
    }
  }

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
        border: Border(bottom: BorderSide(color: NaliraColors.linha)),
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
                              fontFamily: 'Lora',
                              fontSize: 15, fontWeight: FontWeight.w600)),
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
                          size: 14, color: NaliraColors.erro),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(source.lastError,
                            style: const TextStyle(
                                fontSize: 12, color: NaliraColors.erro)),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            tooltip: l10n.moreActions,
            icon: const Icon(Icons.more_vert, size: 19),
            onSelected: (value) async {
              if (value == 'collect') {
                await _collect(context);
              } else if (value == 'edit') {
                if (context.mounted) {
                  await showSourceForm(context, state, source: source);
                }
              } else if (value == 'folder') {
                await _moveFolder(context);
              } else if (value == 'delete') {
                await _delete(context);
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(value: 'collect', child: Text(l10n.collectNow)),
              PopupMenuItem(value: 'edit', child: Text(l10n.editSource)),
              PopupMenuItem(value: 'folder', child: Text(l10n.moveToFolder)),
              PopupMenuItem(
                  value: 'delete', child: Text(l10n.deleteSource)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Add or edit a source in a modal, with feed validation inside and the
/// pasta picker.
Future<void> showSourceForm(BuildContext context, AppState state,
    {Source? source}) {
  return showDialog<void>(
    context: context,
    builder: (context) => Dialog(
      backgroundColor: NaliraColors.leitura,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: _SourceForm(state: state, source: source),
      ),
    ),
  );
}

class _SourceForm extends StatefulWidget {
  const _SourceForm({required this.state, this.source});

  final AppState state;
  final Source? source;

  @override
  State<_SourceForm> createState() => _SourceFormState();
}

class _SourceFormState extends State<_SourceForm> {
  late final _feedUrl =
      TextEditingController(text: widget.source?.feedUrl ?? '');
  late final _name = TextEditingController(text: widget.source?.name ?? '');
  final _topicDisplay = TextEditingController();
  final _newTopic = TextEditingController();
  String _folderId = '';
  String _folderLabel = '';
  bool _topicIsNew = false;
  late String _logo = widget.source?.logo ?? '';
  String? _validation;
  bool _valid = false;
  bool _busy = false;

  bool get _editing => widget.source != null;

  List<String> get _existingTopics {
    final topics = <String>{
      for (final s in widget.state.sources) s.topic,
      for (final s in widget.state.suggested) s.topic,
    }..removeWhere((t) => t.isEmpty);
    final sorted = topics.toList()..sort();
    return sorted;
  }

  @override
  void initState() {
    super.initState();
    final topic = widget.source?.topic ?? '';
    if (topic.isNotEmpty && !_existingTopics.contains(topic)) {
      _topicIsNew = true;
      _newTopic.text = topic;
    } else {
      _topicDisplay.text = topic;
    }
    _folderId = widget.source?.folderId ?? '';
    _folderLabel = widget.state.folders
        .where((f) => f.id == _folderId)
        .map((f) => f.name)
        .firstOrNull ?? '';
  }

  @override
  void dispose() {
    _feedUrl.dispose();
    _name.dispose();
    _topicDisplay.dispose();
    _newTopic.dispose();
    super.dispose();
  }

  Future<void> _pickTopic() async {
    final l10n = AppLocalizations.of(context);
    final picked = await pickOption<String>(
      context,
      title: l10n.sourceTopic,
      options: [
        for (final topic in _existingTopics)
          (value: topic, label: topic, icon: null),
        (value: '__new__', label: l10n.newTopic, icon: Icons.add),
      ],
      current: _topicIsNew
          ? '__new__'
          : (_topicDisplay.text.isEmpty ? null : _topicDisplay.text),
    );
    if (picked == null) return;
    if (picked == '__new__') {
      setState(() {
        _topicIsNew = true;
        _newTopic.text = '';
      });
    } else {
      setState(() {
        _topicIsNew = false;
        _topicDisplay.text = picked;
      });
    }
  }

  Future<void> _pickFolder() async {
    final l10n = AppLocalizations.of(context);
    final picked = await pickOption<String>(
      context,
      title: l10n.folder,
      current: _folderId,
      options: [
        (value: '', label: l10n.noFolder, icon: Icons.folder_open),
        for (final folder in widget.state.folders)
          (value: folder.id, label: folder.name, icon: Icons.folder_outlined),
        (value: '__new__', label: l10n.newFolder,
            icon: Icons.create_new_folder_outlined),
      ],
    );
    if (picked == null) return;
    if (picked == '__new__') {
      await showFolderForm(context, widget.state);
      final fresh = widget.state.folders;
      if (!mounted || fresh.isEmpty) return;
      setState(() {
        _folderId = fresh.last.id;
        _folderLabel = fresh.last.name;
      });
      return;
    }
    setState(() {
      _folderId = picked;
      _folderLabel = widget.state.folders
          .where((f) => f.id == picked)
          .map((f) => f.name)
          .firstOrNull ?? '';
    });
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
    final topic =
        _topicIsNew ? _newTopic.text.trim() : _topicDisplay.text.trim();
    setState(() => _busy = true);
    try {
      if (_editing) {
        await widget.state.api.patch('/api/sources/${widget.source!.id}', {
          'name': _name.text.trim(),
          'topic': topic,
          'logo': _logo,
          'folderId': _folderId,
        });
      } else {
        await widget.state.api.post('/api/sources', {
          'feedUrl': _feedUrl.text.trim(),
          'name': _name.text.trim(),
          'topic': topic,
          'folderId': _folderId,
          if (_logo.startsWith('data:')) 'logo': _logo,
        });
      }
      await widget.state.loadSources();
      await widget.state.loadFolders();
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
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _editing ? l10n.editSource : l10n.addSource,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
                IconButton(
                  tooltip: l10n.cancel,
                  icon: const Icon(Icons.close, size: 20),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 16),
            NaliraField(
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
                    color: _valid ? NaliraColors.ok : NaliraColors.erro,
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
            NaliraField(controller: _name, label: l10n.sourceName),
            const SizedBox(height: 14),
            TextField(
              controller: _topicDisplay,
              readOnly: true,
              onTap: _pickTopic,
              style: const TextStyle(
                  fontFamily: 'Mulish', fontSize: 14, color: NaliraColors.tinta),
              decoration: InputDecoration(
                labelText: l10n.sourceTopic,
                hintText: l10n.chooseTopic,
                suffixIcon: const Icon(Icons.arrow_drop_down),
              ),
            ),
            if (_topicIsNew) ...[
              const SizedBox(height: 14),
              NaliraField(controller: _newTopic, label: l10n.newTopic),
            ],
            const SizedBox(height: 14),
            TextField(
              controller: TextEditingController(text: _folderLabel),
              readOnly: true,
              onTap: _pickFolder,
              style: const TextStyle(
                  fontFamily: 'Mulish', fontSize: 14, color: NaliraColors.tinta),
              decoration: InputDecoration(
                labelText: l10n.folder,
                hintText: l10n.noFolder,
                suffixIcon: const Icon(Icons.arrow_drop_down),
              ),
            ),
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
    );
  }
}
