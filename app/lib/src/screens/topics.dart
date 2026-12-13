import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../article_widgets.dart';
import '../widgets.dart';

/// Topics I follow, as a structured list with follow state.
class TopicsScreen extends StatefulWidget {
  const TopicsScreen({super.key, required this.state});

  final AppState state;

  @override
  State<TopicsScreen> createState() => _TopicsScreenState();
}

class _TopicsScreenState extends State<TopicsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => widget.state.loadTopics());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 880),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              children: [
                Text(l10n.topicsTitle,
                    style: Theme.of(context).textTheme.headlineLarge),
                const SizedBox(height: 3),
                Text(l10n.topicsSub,
                    style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 14),
                const EditionRule(),
                const SizedBox(height: 10),
                if (widget.state.topics.isEmpty)
                  EmptyState(title: l10n.topicsTitle, body: l10n.topicsEmpty)
                else
                  for (final topic in widget.state.topics)
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      decoration: const BoxDecoration(
                        border: Border(
                            bottom: BorderSide(color: VerlaColors.linha)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 4, height: 36,
                            margin: const EdgeInsets.only(right: 12),
                            color: topic.followed
                                ? VerlaColors.acento
                                : VerlaColors.linha,
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(topic.topic,
                                    style: const TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700)),
                                Text(
                                  l10n.articlesInSource(topic.articles),
                                  style: tabular.merge(
                                      Theme.of(context).textTheme.bodySmall),
                                ),
                              ],
                            ),
                          ),
                          if (topic.followed)
                            OutlinedButton.icon(
                              onPressed: () => _toggle(topic, false),
                              icon: const Icon(Icons.check, size: 16),
                              label: Text(l10n.following),
                            )
                          else
                            FilledButton(
                              onPressed: () => _toggle(topic, true),
                              child: Text(l10n.follow),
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

  Future<void> _toggle(TopicInfo topic, bool follow) async {
    final followed = widget.state.topics
        .where((t) => t.followed)
        .map((t) => t.topic)
        .toSet();
    if (follow) {
      followed.add(topic.topic);
    } else {
      followed.remove(topic.topic);
    }
    try {
      await widget.state.setFollowed(followed.toList());
    } on Exception catch (error) {
      if (mounted) showToast(context, errorMessage(context, error), error: true);
    }
  }
}
