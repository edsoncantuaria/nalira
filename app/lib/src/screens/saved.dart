import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../store.dart';
import '../theme.dart';
import '../article_widgets.dart';
import '../widgets.dart';
import 'reader.dart';

class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key, required this.state});

  final AppState state;

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  bool _favoritesTab = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.state.loadSaved());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        final articles =
            _favoritesTab ? widget.state.favorites : widget.state.offlineArticles;
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 880),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              children: [
                Text(l10n.savedTitle,
                    style: Theme.of(context).textTheme.headlineLarge),
                const SizedBox(height: 14),
                const EditionRule(),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _Tab(
                      label: l10n.savedFavorites,
                      selected: _favoritesTab,
                      onTap: () => setState(() => _favoritesTab = true),
                    ),
                    const SizedBox(width: 8),
                    _Tab(
                      label: l10n.savedOfflineTab,
                      selected: !_favoritesTab,
                      onTap: () => setState(() => _favoritesTab = false),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (articles.isEmpty)
                  EmptyState(title: l10n.savedTitle, body: l10n.savedEmpty)
                else
                  for (final article in articles)
                    ArticleRow(
                      article: article,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ReaderScreen(
                              state: widget.state, article: article),
                        ),
                      ),
                      onFavorite: () async {
                        await widget.state.setArticleState(article.id,
                            favorite: !article.favorite);
                        await widget.state.loadSaved();
                        await widget.state.loadEdition();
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

class _Tab extends StatelessWidget {
  const _Tab({required this.label, required this.selected, required this.onTap});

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
        borderRadius: BorderRadius.circular(7),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: selected
                ? VerlaColors.superficieRecuada
                : VerlaColors.superficie,
            border: Border.all(
              color: selected ? VerlaColors.acento : VerlaColors.linha,
              width: selected ? 1.6 : 1,
            ),
            borderRadius: BorderRadius.circular(7),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: selected ? VerlaColors.tinta : VerlaColors.tintaSecundaria,
            ),
          ),
        ),
      ),
    );
  }
}
