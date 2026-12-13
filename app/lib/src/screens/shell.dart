import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../store.dart';
import '../theme.dart';
import 'account.dart';
import 'edition.dart';
import 'saved.dart';
import 'sources.dart';
import 'topics.dart';

/// Navigation: a narrow white rail on wide screens, the standard white
/// bottom bar on mobile. The news-red accent only marks the selection.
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
      } on Exception {
        // The edition screen shows the empty/error state with retry.
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final destinations = <({IconData icon, String label})>[
      (icon: Icons.newspaper_outlined, label: l10n.navEdition),
      (icon: Icons.rss_feed, label: l10n.navSources),
      (icon: Icons.star_border, label: l10n.navSaved),
      (icon: Icons.topic_outlined, label: l10n.navTopics),
      (icon: Icons.person_outline, label: l10n.navAccount),
    ];
    final pages = [
      EditionScreen(state: widget.state),
      SourcesScreen(state: widget.state),
      SavedScreen(state: widget.state),
      TopicsScreen(state: widget.state),
      AccountScreen(state: widget.state),
    ];
    final wide = MediaQuery.sizeOf(context).width >= 900;
    if (!wide) {
      return Scaffold(
        body: SafeArea(child: IndexedStack(index: _index, children: pages)),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          backgroundColor: VerlaColors.superficie,
          indicatorColor: Colors.transparent,
          destinations: [
            for (final d in destinations)
              NavigationDestination(icon: Icon(d.icon), label: d.label),
          ],
        ),
      );
    }
    return Scaffold(
      body: Row(
        children: [
          Container(
            width: 84,
            decoration: const BoxDecoration(
              color: VerlaColors.superficie,
              border: Border(right: BorderSide(color: VerlaColors.linha)),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 18),
                  Container(
                    width: 28, height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: VerlaColors.tinta,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text('Ve',
                        style: TextStyle(
                          color: Colors.white, fontSize: 12,
                          fontWeight: FontWeight.w600,
                        )),
                  ),
                  const SizedBox(height: 22),
                  for (var i = 0; i < destinations.length; i++)
                    _RailItem(
                      icon: destinations[i].icon,
                      label: destinations[i].label,
                      selected: _index == i,
                      onTap: () => setState(() => _index = i),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: SafeArea(
              child: IndexedStack(index: _index, children: pages),
            ),
          ),
        ],
      ),
    );
  }
}

class _RailItem extends StatelessWidget {
  const _RailItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: selected
                    ? VerlaColors.acento
                    : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Column(
            children: [
              Icon(icon,
                  size: 18,
                  color: selected
                      ? VerlaColors.acento
                      : VerlaColors.tintaSecundaria),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected ? VerlaColors.tinta : VerlaColors.tintaSecundaria,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
