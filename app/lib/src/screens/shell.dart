import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../article_widgets.dart';
import '../widgets.dart';
import 'account.dart';
import 'edition.dart';
import 'reader.dart';
import 'saved.dart';
import 'search.dart';
import 'sources.dart';

/// Navigation: the deep-indigo sources/pastas column on wide screens
/// (collapsible to icon-only, state persisted), the standard bottom bar
/// with five destinations on the phone. Menus carry no counters.
class ShellScreen extends StatefulWidget {
  const ShellScreen({super.key, required this.state});

  final AppState state;

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await widget.state.loadEdition();
        await widget.state.loadSources();
        await widget.state.loadFolders();
        await widget.state.loadTopics();
      } on Exception {
        // The screens show their own empty/error states with retry.
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final destinations = <({IconData icon, String label})>[
      (icon: Icons.menu_book, label: l10n.navEdition),
      (icon: Icons.rss_feed, label: l10n.navSources),
      (icon: Icons.star_border, label: l10n.navSaved),
      (icon: Icons.search, label: l10n.navSearch),
      (icon: Icons.person_outline, label: l10n.navAccount),
    ];
    Widget pageFor(int index) => switch (index) {
      0 => EditionScreen(state: widget.state),
      1 => SourcesScreen(state: widget.state),
      2 => SavedScreen(state: widget.state),
      3 => SearchScreen(state: widget.state),
      _ => AccountScreen(state: widget.state),
    };

    final width = MediaQuery.sizeOf(context).width;
    if (width < 1100) {
      return Scaffold(
        body: SafeArea(
          child: IndexedStack(
            index: _index,
            children: [
              pageFor(0),
              pageFor(1),
              pageFor(2),
              pageFor(3),
              pageFor(4),
            ],
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: [
            for (final d in destinations)
              NavigationDestination(icon: Icon(d.icon), label: d.label),
          ],
        ),
      );
    }

    // Wide: sources column + page, reading pane beside the river.
    final readerPane = widget.state.reading;
    final showPane = readerPane != null && (_index == 0 || _index == 3);
    return Scaffold(
      backgroundColor: NaliraColors.papel,
      body: Row(
        children: [
          _SourcesColumn(
            state: widget.state,
            destinations: destinations,
            index: _index,
            onSelect: (i) => setState(() => _index = i),
          ),
          Expanded(
            child: SafeArea(
              child: showPane && width >= 1200
                  ? Row(
                      children: [
                        Expanded(child: pageFor(_index)),
                        Container(
                          width: 470,
                          margin: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: NaliraColors.leitura,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: NaliraColors.linha),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: ReaderView(
                            state: widget.state,
                            article: readerPane,
                            onClose: widget.state.closeReader,
                          ),
                        ),
                      ],
                    )
                  : pageFor(_index),
            ),
          ),
        ],
      ),
    );
  }
}

/// The indigo column: destinations on top, then the pastas/topics/
/// sources tree when the edition is active. Collapses to icon-only.
class _SourcesColumn extends StatelessWidget {
  const _SourcesColumn({
    required this.state,
    required this.destinations,
    required this.index,
    required this.onSelect,
  });

  final AppState state;
  final List<({IconData icon, String label})> destinations;
  final int index;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final collapsedNow = state.columnCollapsed;
        return Container(
          width: collapsedNow ? 64 : 236,
          color: NaliraColors.indigo,
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: collapsedNow ? 10 : 16,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: NaliraColors.acento,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Icon(
                          Icons.menu_book,
                          size: 17,
                          color: NaliraColors.leitura,
                        ),
                      ),
                      if (!collapsedNow) ...[
                        const SizedBox(width: 9),
                        const Expanded(
                          child: Text(
                            'Nalira',
                            style: TextStyle(
                              fontFamily: 'Lora',
                              color: NaliraColors.leitura,
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                for (var i = 0; i < destinations.length; i++)
                  _NavItem(
                    icon: destinations[i].icon,
                    label: destinations[i].label,
                    selected: index == i,
                    collapsed: collapsedNow,
                    onTap: () => onSelect(i),
                  ),
                const SizedBox(height: 6),
                const Divider(height: 1, color: NaliraColors.indigoLinha),
                Expanded(
                  child: collapsedNow
                      ? const SizedBox.shrink()
                      : _SourceTree(state: state),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: collapsedNow ? 8 : 12,
                    vertical: 8,
                  ),
                  child: collapsedNow
                      ? IconButton(
                          tooltip: l10n.expandColumn,
                          icon: const Icon(
                            Icons.chevron_right,
                            size: 22,
                            color: NaliraColors.indigoTexto,
                          ),
                          onPressed: () => state.setColumnCollapsed(false),
                        )
                      : TextButton.icon(
                          onPressed: () => state.setColumnCollapsed(true),
                          icon: const Icon(Icons.chevron_left, size: 18),
                          label: Text(
                            l10n.collapseColumn,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Mulish',
                              fontSize: 12.5,
                              color: NaliraColors.indigoTexto,
                            ),
                          ),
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

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.collapsed,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final bool collapsed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? NaliraColors.leitura : NaliraColors.indigoTexto;
    final row = InkWell(
      onTap: onTap,
      child: Container(
        height: 44,
        margin: const EdgeInsets.symmetric(horizontal: 8),
        padding: EdgeInsets.symmetric(horizontal: collapsed ? 0 : 10),
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(
          color: selected ? NaliraColors.indigoLinha : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: collapsed
            ? Center(child: Icon(icon, size: 20, color: color))
            : Row(
                children: [
                  Icon(icon, size: 18, color: color),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Mulish',
                        fontSize: 13.5,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: color,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: collapsed ? Tooltip(message: label, child: row) : row,
    );
  }
}

/// Pastas, followed topics and sources inside the column.
class _SourceTree extends StatelessWidget {
  const _SourceTree({required this.state});

  final AppState state;

  Future<void> _manage(BuildContext context, Folder folder) async {
    final l10n = AppLocalizations.of(context);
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
      final controller = TextEditingController(text: folder.name);
      final saved = await confirmNameModal(
        context,
        l10n.renameFolder,
        l10n.saveFolder,
        controller: controller,
      );
      if (saved == true) {
        try {
          await state.renameFolder(folder.id, controller.text.trim());
        } on Exception catch (error) {
          if (context.mounted) {
            showToast(context, errorMessage(context, error), error: true);
          }
        }
      }
      controller.dispose();
    } else if (action == 'delete') {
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
        } on Exception catch (error) {
          if (context.mounted) {
            showToast(context, errorMessage(context, error), error: true);
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final followedTopics = state.topics.where((t) => t.followed).toList();
    final sourcesByFolder = <String, List<Source>>{};
    for (final source in state.sources) {
      sourcesByFolder.putIfAbsent(source.folderId, () => []).add(source);
    }
    final loose = sourcesByFolder[''] ?? const <Source>[];
    final children = <Widget>[
      const SizedBox(height: 12),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: ColumnLabel(
          label: l10n.folders,
          action: Icons.add,
          actionLabel: l10n.newFolder,
          onAction: () => showFolderForm(context, state),
        ),
      ),
      const SizedBox(height: 2),
      for (final folder in state.folders)
        _TreeNode(
          icon: Icons.folder_outlined,
          label: folder.name,
          trailing: Icons.more_horiz,
          selected: state.scope.type == 'folder' && state.scope.id == folder.id,
          onTap: () => state.setScope(Scope.folder(folder.id, folder.name)),
          onTrailing: () => _manage(context, folder),
        ),
      if (state.folders.isEmpty)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
          child: Text(
            l10n.foldersEmpty,
            style: const TextStyle(
              fontFamily: 'Mulish',
              fontSize: 12,
              color: NaliraColors.indigoTexto,
            ),
          ),
        ),
      const SizedBox(height: 14),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: ColumnLabel(label: l10n.topicsFollowed),
      ),
      const SizedBox(height: 2),
      if (followedTopics.isEmpty)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
          child: Text(
            l10n.topicsFollowedEmpty,
            style: const TextStyle(
              fontFamily: 'Mulish',
              fontSize: 12,
              color: NaliraColors.indigoTexto,
            ),
          ),
        )
      else
        for (final topic in followedTopics)
          _TreeNode(
            icon: Icons.label_outline,
            label: topic.topic,
            selected:
                state.scope.type == 'topic' && state.scope.label == topic.topic,
            onTap: () => state.setScope(Scope.topic(topic.topic)),
          ),
      const SizedBox(height: 14),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: ColumnLabel(label: l10n.navSources),
      ),
      const SizedBox(height: 2),
      if (state.sources.isEmpty)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
          child: Text(
            l10n.sourcesTreeEmpty,
            style: const TextStyle(
              fontFamily: 'Mulish',
              fontSize: 12,
              color: NaliraColors.indigoTexto,
            ),
          ),
        )
      else ...[
        for (final folder in state.folders) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 2),
            child: Text(
              folder.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Mulish',
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: NaliraColors.indigoTexto,
              ),
            ),
          ),
          for (final source in sourcesByFolder[folder.id] ?? const <Source>[])
            _TreeSource(source: source, state: state),
        ],
        if (loose.isNotEmpty) ...[
          const Padding(padding: EdgeInsets.only(top: 6)),
          for (final source in loose) _TreeSource(source: source, state: state),
        ],
      ],
      const SizedBox(height: 12),
    ];
    return ListView(padding: EdgeInsets.zero, children: children);
  }
}

class _TreeNode extends StatelessWidget {
  const _TreeNode({
    required this.icon,
    required this.label,
    this.selected = false,
    this.trailing,
    this.onTap,
    this.onTrailing,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final IconData? trailing;
  final VoidCallback? onTap;
  final VoidCallback? onTrailing;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        color: selected ? NaliraColors.indigoLinha : Colors.transparent,
        child: Row(
          children: [
            Icon(
              icon,
              size: 15,
              color: selected ? NaliraColors.leitura : NaliraColors.indigoTexto,
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Mulish',
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected
                      ? NaliraColors.leitura
                      : NaliraColors.indigoTexto,
                ),
              ),
            ),
            if (trailing != null)
              InkWell(
                onTap: onTrailing,
                borderRadius: BorderRadius.circular(4),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(
                    trailing,
                    size: 15,
                    color: NaliraColors.indigoTexto,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TreeSource extends StatelessWidget {
  const _TreeSource({required this.source, required this.state});

  final Source source;
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => state.setScope(Scope.source(source.id, source.name)),
      child: Container(
        height: 36,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
        color: state.scope.type == 'source' && state.scope.id == source.id
            ? NaliraColors.indigoLinha
            : Colors.transparent,
        child: Row(
          children: [
            PhotoAvatar(
              photo: source.logo,
              name: source.name,
              size: 18,
              radius: 4,
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                source.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Mulish',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color:
                      state.scope.type == 'source' &&
                          state.scope.id == source.id
                      ? NaliraColors.leitura
                      : NaliraColors.indigoTexto,
                ),
              ),
            ),
            if (source.lastError.isNotEmpty)
              const Icon(
                Icons.error_outline,
                size: 13,
                color: Color(0xFFF2A493),
              ),
          ],
        ),
      ),
    );
  }
}
