import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../article_widgets.dart';
import '../widgets.dart';

/// Followed topics as a section list with follow state, used on the
/// sources screen. Following a topic lifts its stories to the lead of
/// the edition and the digest.
class FollowedTopicsSection extends StatefulWidget {
  const FollowedTopicsSection({super.key, required this.state});

  final AppState state;

  @override
  State<FollowedTopicsSection> createState() => _FollowedTopicsSectionState();
}

class _FollowedTopicsSectionState extends State<FollowedTopicsSection> {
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
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.topicsTitle,
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 3),
            Text(l10n.topicsSub, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 12),
            if (widget.state.topics.isEmpty)
              Text(l10n.topicsEmpty, style: Theme.of(context).textTheme.bodyMedium)
            else
              for (final topic in widget.state.topics)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: const BoxDecoration(
                    border: Border(
                        bottom: BorderSide(color: NaliraColors.linha)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 5, height: 32,
                        margin: const EdgeInsets.only(right: 12),
                        decoration: BoxDecoration(
                          color: topic.followed
                              ? NaliraColors.acento
                              : NaliraColors.linha,
                          borderRadius: BorderRadius.circular(1.5),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(topic.topic,
                                style: const TextStyle(
                                    fontFamily: 'Lora',
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600)),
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
