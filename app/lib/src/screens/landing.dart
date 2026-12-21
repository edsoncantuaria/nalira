import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../lang_switch.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'auth.dart';

/// Landing on the cold paper field: asymmetric hero with the interactive
/// proof as the single protagonist — choose example topics, watch the
/// deduplicated edition assemble, open the clean reading, save offline
/// and set the digest hour. One primary CTA; no first person.
class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key, required this.state});

  final AppState state;

  void _openAuth(BuildContext context, AuthMode mode) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AuthScreen(state: state, mode: mode),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1000;
    return Scaffold(
      backgroundColor: NaliraColors.papel,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: wide ? 48 : 20,
                  vertical: 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _TopBar(
                      state: state,
                      onLogin: () => _openAuth(context, AuthMode.login),
                    ),
                    SizedBox(height: wide ? 54 : 36),
                    wide
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 10,
                                child: _Hero(
                                  onStart: () =>
                                      _openAuth(context, AuthMode.register),
                                ),
                              ),
                              const SizedBox(width: 40),
                              Expanded(flex: 11, child: _ProofFrame()),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _Hero(
                                onStart: () =>
                                    _openAuth(context, AuthMode.register),
                              ),
                              const SizedBox(height: 36),
                              const _ProofFrame(),
                            ],
                          ),
                    const SizedBox(height: 64),
                    const _HowItWorks(),
                    const SizedBox(height: 56),
                    const _Plans(),
                    const SizedBox(height: 56),
                    const _Faq(),
                    const SizedBox(height: 48),
                    const _Footer(),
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

class _TopBar extends StatelessWidget {
  const _TopBar({required this.state, required this.onLogin});

  final AppState state;
  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final narrow = MediaQuery.sizeOf(context).width < 420;
    return Row(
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
        if (!narrow) ...[
          const SizedBox(width: 9),
          const Text(
            'Nalira',
            style: TextStyle(
              fontFamily: 'Lora',
              fontSize: 17.5,
              fontWeight: FontWeight.w600,
              color: NaliraColors.tinta,
            ),
          ),
        ],
        const Spacer(),
        LangSwitch(
          localeCode: state.localeCode,
          label: l10n.language,
          onChanged: state.setLocale,
        ),
        TextButton(
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            minimumSize: const Size(0, 44),
          ),
          onPressed: onLogin,
          child: Text(l10n.landingHaveAccount, maxLines: 1),
        ),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 1000;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MarkerTab(label: l10n.landingKicker),
        const SizedBox(height: 18),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Text(
            l10n.landingHeadline,
            style: TextStyle(
              fontFamily: 'Lora',
              color: NaliraColors.tinta,
              fontSize: wide ? 46 : 34,
              height: 1.12,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.5,
            ),
          ),
        ),
        const SizedBox(height: 18),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Text(
            l10n.landingSub,
            style: TextStyle(
              fontFamily: 'Mulish',
              color: NaliraColors.tintaSecundaria,
              fontSize: 16,
              height: 1.6,
            ),
          ),
        ),
        const SizedBox(height: 26),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 50),
            padding: const EdgeInsets.symmetric(horizontal: 26),
            textStyle: const TextStyle(
              fontFamily: 'Mulish',
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          onPressed: onStart,
          child: Text(l10n.landingStart),
        ),
        const SizedBox(height: 10),
        Text(
          l10n.landingLimitNote,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

/// The single protagonist: a real proof of the interface — the indigo
/// column, the deduplicated river, clean reading and the digest hour.
class _ProofFrame extends StatefulWidget {
  const _ProofFrame();

  @override
  State<_ProofFrame> createState() => _ProofFrameState();
}

class _ProofFrameState extends State<_ProofFrame> {
  final _topics = <String>{};
  int _stage = 0; // 0 topics, 1 edition, 2 reading, 3 digest
  bool _favorite = false;
  bool _offline = false;
  int _digestHour = -1;
  int? _openedStory;

  bool get _reduce =>
      MediaQuery.of(context).disableAnimations ||
      WidgetsBinding
          .instance
          .platformDispatcher
          .accessibilityFeatures
          .reduceMotion;

  Duration get _anim =>
      _reduce ? Duration.zero : const Duration(milliseconds: 240);

  void _reset() {
    setState(() {
      _topics.clear();
      _stage = 0;
      _favorite = false;
      _offline = false;
      _digestHour = -1;
      _openedStory = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(
        color: NaliraColors.leitura,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: NaliraColors.linha),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Window head: product mark + proof reset.
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
            child: Row(
              children: [
                Expanded(child: MarkerTab(label: l10n.landingProofKicker)),
                IconButton(
                  tooltip: l10n.proofReset,
                  icon: const Icon(Icons.refresh, size: 18),
                  onPressed: _reset,
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          SizedBox(
            height: 470,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // The indigo sources column, as in the real product.
                Container(
                  width: 56,
                  color: NaliraColors.indigo,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Column(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: NaliraColors.acento,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: const Icon(
                          Icons.menu_book,
                          size: 14,
                          color: NaliraColors.leitura,
                        ),
                      ),
                      const SizedBox(height: 18),
                      for (final (icon, active) in [
                        (Icons.menu_book, true),
                        (Icons.rss_feed, false),
                        (Icons.star_border, false),
                        (Icons.search, false),
                        (Icons.person_outline, false),
                      ])
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Icon(
                            icon,
                            size: 17,
                            color: active
                                ? NaliraColors.leitura
                                : NaliraColors.indigoTexto,
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: _anim,
                    switchInCurve: Curves.easeOutCubic,
                    transitionBuilder: (child, animation) => _reduce
                        ? child
                        : FadeTransition(
                            opacity: animation,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0, 0.03),
                                end: Offset.zero,
                              ).animate(animation),
                              child: child,
                            ),
                          ),
                    child: Padding(
                      key: ValueKey<int>(_stage),
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                      child: _stageContent(context, l10n),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _stageContent(BuildContext context, AppLocalizations l10n) {
    return switch (_stage) {
      0 => _topicsStage(context, l10n),
      1 => _editionStage(context, l10n),
      2 => _readingStage(context, l10n),
      _ => _digestStage(context, l10n),
    };
  }

  // ---- stage 0: pick example topics ------------------------------------

  Widget _topicsStage(BuildContext context, AppLocalizations l10n) {
    final topics = [
      l10n.proofTopicCity,
      l10n.proofTopicWorld,
      l10n.proofTopicTech,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.proofTopicsTitle,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.proofTopicsBody,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 18),
                MarkerTab(label: l10n.proofTopicsLabel),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final topic in topics)
                      InkWell(
                        onTap: () => setState(() {
                          if (_topics.contains(topic)) {
                            _topics.remove(topic);
                          } else {
                            _topics.add(topic);
                          }
                        }),
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          height: 40,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _topics.contains(topic)
                                ? NaliraColors.indigo
                                : NaliraColors.papel,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: _topics.contains(topic)
                                  ? NaliraColors.indigo
                                  : NaliraColors.linha,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _topics.contains(topic)
                                    ? Icons.check
                                    : Icons.label_outline,
                                size: 15,
                                color: _topics.contains(topic)
                                    ? NaliraColors.leitura
                                    : NaliraColors.tintaSecundaria,
                              ),
                              const SizedBox(width: 7),
                              Text(
                                topic,
                                style: TextStyle(
                                  fontFamily: 'Mulish',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: _topics.contains(topic)
                                      ? NaliraColors.leitura
                                      : NaliraColors.tinta,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        FilledButton(
          onPressed: _topics.isEmpty ? null : () => setState(() => _stage = 1),
          child: Text(l10n.proofAssemble),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.proofAssembleNote,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  // ---- stage 1: the deduplicated edition -------------------------------

  Widget _editionStage(BuildContext context, AppLocalizations l10n) {
    final stories = [
      (l10n.proofStory1Title, l10n.proofStory1Source, true),
      (l10n.proofStory2Title, l10n.proofStory2Source, false),
      (l10n.proofStory3Title, l10n.proofStory3Source, false),
      (l10n.proofStory4Title, l10n.proofStory4Source, false),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MarkerTab(label: l10n.proofEditionLabel),
        const SizedBox(height: 6),
        Text(
          l10n.proofEditionTitle,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 10),
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              for (var i = 0; i < stories.length; i++) ...[
                InkWell(
                  onTap: () => setState(() {
                    _openedStory = i;
                    _stage = 2;
                  }),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: NaliraColors.linha),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 14,
                          child: Container(
                            width: 6,
                            height: 6,
                            margin: const EdgeInsets.only(top: 7),
                            decoration: BoxDecoration(
                              color: NaliraColors.acento,
                              borderRadius: BorderRadius.circular(1.5),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                stories[i].$1,
                                style: const TextStyle(
                                  fontFamily: 'Lora',
                                  fontSize: 14.5,
                                  height: 1.3,
                                  fontWeight: FontWeight.w600,
                                  color: NaliraColors.tinta,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                stories[i].$2,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              if (i == 1) ...[
                                const SizedBox(height: 5),
                                Text(
                                  l10n.proofDuplicateNote,
                                  style: const TextStyle(
                                    fontFamily: 'Mulish',
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: NaliraColors.ok,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        Text(
          l10n.proofEditionNote,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  // ---- stage 2: clean reading ------------------------------------------

  Widget _readingStage(BuildContext context, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MarkerTab(label: l10n.proofReadingKicker),
                const SizedBox(height: 6),
                Text(
                  _openedStory == 0
                      ? l10n.proofStory1Title
                      : l10n.proofStory2Title,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 10),
                Text(
                  l10n.proofReadingBody,
                  style: const TextStyle(
                    fontFamily: 'Lora',
                    fontSize: 14,
                    height: 1.65,
                    fontWeight: FontWeight.w500,
                    color: NaliraColors.tinta,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => setState(() => _favorite = !_favorite),
                      icon: Icon(
                        _favorite ? Icons.star : Icons.star_border,
                        size: 17,
                        color: _favorite
                            ? NaliraColors.acento
                            : NaliraColors.tintaSecundaria,
                      ),
                      label: Text(l10n.proofFavorite),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: () => setState(() => _offline = !_offline),
                      icon: Icon(
                        _offline
                            ? Icons.download_done
                            : Icons.download_outlined,
                        size: 17,
                        color: _offline
                            ? NaliraColors.ok
                            : NaliraColors.tintaSecundaria,
                      ),
                      label: Text(l10n.proofOffline),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Row(
          children: [
            TextButton(
              onPressed: () => setState(() => _stage = 1),
              child: Text(l10n.proofBackEdition),
            ),
            const Spacer(),
            FilledButton(
              onPressed: () => setState(() => _stage = 3),
              child: Text(l10n.proofDigestNext),
            ),
          ],
        ),
      ],
    );
  }

  // ---- stage 3: digest hour ---------------------------------------------

  Widget _digestStage(BuildContext context, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MarkerTab(label: l10n.proofDigestTitle),
                const SizedBox(height: 6),
                Text(
                  l10n.proofDigestHeading,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.proofDigestBody,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final hour in [6, 12, 19])
                      InkWell(
                        onTap: () => setState(() => _digestHour = hour),
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          height: 40,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _digestHour == hour
                                ? NaliraColors.indigo
                                : NaliraColors.papel,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: _digestHour == hour
                                  ? NaliraColors.indigo
                                  : NaliraColors.linha,
                            ),
                          ),
                          child: Text(
                            '${hour.toString().padLeft(2, '0')}:00',
                            style: TextStyle(
                              fontFamily: 'Mulish',
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: _digestHour == hour
                                  ? NaliraColors.leitura
                                  : NaliraColors.tinta,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                AnimatedSwitcher(
                  duration: _anim,
                  child: _digestHour >= 0
                      ? Container(
                          key: const ValueKey<int>(1),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: NaliraColors.papel,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: NaliraColors.linha),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.mail_outline,
                                size: 17,
                                color: NaliraColors.ok,
                              ),
                              const SizedBox(width: 9),
                              Expanded(
                                child: Text(
                                  l10n.proofDigestSent(
                                    _digestHour.toString().padLeft(2, '0'),
                                  ),
                                  style: const TextStyle(
                                    fontFamily: 'Mulish',
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: NaliraColors.tinta,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : const SizedBox(key: ValueKey<int>(0)),
                ),
              ],
            ),
          ),
        ),
        Row(
          children: [
            TextButton(
              onPressed: () => setState(() => _stage = 2),
              child: Text(l10n.proofBackReading),
            ),
            const Spacer(),
            TextButton(onPressed: _reset, child: Text(l10n.proofReset)),
          ],
        ),
      ],
    );
  }
}

/// The journey in numbered lines, not a card grid.
class _HowItWorks extends StatelessWidget {
  const _HowItWorks();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final steps = [
      (l10n.landingStep1Title, l10n.landingStep1Body),
      (l10n.landingStep2Title, l10n.landingStep2Body),
      (l10n.landingStep3Title, l10n.landingStep3Body),
      (l10n.landingStep4Title, l10n.landingStep4Body),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MarkerTab(label: l10n.landingHowTitle),
        const SizedBox(height: 16),
        for (var i = 0; i < steps.length; i++)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: NaliraColors.linha)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(
                  width: 30,
                  child: Padding(
                    padding: EdgeInsets.only(top: 7),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: SizedBox(
                        width: 9,
                        height: 9,
                        child: ColoredBox(color: NaliraColors.acento),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        steps[i].$1,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        steps[i].$2,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Plans extends StatelessWidget {
  const _Plans();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MarkerTab(label: l10n.landingPlans),
        const SizedBox(height: 16),
        _PlanLine(
          name: l10n.planFree,
          price: 'R\$ 0',
          body: l10n.planFreeBody,
          highlight: false,
        ),
        _PlanLine(
          name: l10n.planPro,
          price: 'R\$ 19,90',
          body: l10n.planProBody,
          highlight: true,
        ),
        const SizedBox(height: 10),
        Text(l10n.planNote, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _PlanLine extends StatelessWidget {
  const _PlanLine({
    required this.name,
    required this.price,
    required this.body,
    required this.highlight,
  });

  final String name;
  final String price;
  final String body;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: NaliraColors.linha),
          left: BorderSide(
            color: highlight ? NaliraColors.acento : Colors.transparent,
            width: 3,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              name,
              style: const TextStyle(
                fontFamily: 'Lora',
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: NaliraColors.tinta,
              ),
            ),
          ),
          SizedBox(
            width: 100,
            child: Text(
              price,
              style: const TextStyle(
                fontFamily: 'Mulish',
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: NaliraColors.tinta,
              ),
            ),
          ),
          Expanded(
            child: Text(body, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}

/// Own FAQ disclosure.
class _Faq extends StatefulWidget {
  const _Faq();

  @override
  State<_Faq> createState() => _FaqState();
}

class _FaqState extends State<_Faq> {
  int _open = -1;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = [
      (l10n.faq1Q, l10n.faq1A),
      (l10n.faq2Q, l10n.faq2A),
      (l10n.faq3Q, l10n.faq3A),
      (l10n.faq4Q, l10n.faq4A),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MarkerTab(label: l10n.landingFaq),
        const SizedBox(height: 12),
        for (var i = 0; i < items.length; i++)
          Container(
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: NaliraColors.linha)),
            ),
            child: Column(
              children: [
                InkWell(
                  onTap: () => setState(() => _open = _open == i ? -1 : i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            items[i].$1,
                            style: const TextStyle(
                              fontFamily: 'Mulish',
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: NaliraColors.tinta,
                            ),
                          ),
                        ),
                        Icon(
                          _open == i ? Icons.expand_less : Icons.expand_more,
                          size: 20,
                          color: NaliraColors.tintaSecundaria,
                        ),
                      ],
                    ),
                  ),
                ),
                if (_open == i)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(0, 0, 24, 16),
                    child: Text(
                      items[i].$2,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 1),
        const SizedBox(height: 18),
        Row(
          children: [
            Container(
              width: 22,
              height: 22,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: NaliraColors.acento,
                borderRadius: BorderRadius.circular(5),
              ),
              child: const Icon(
                Icons.menu_book,
                size: 13,
                color: NaliraColors.leitura,
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'Nalira',
              style: TextStyle(
                fontFamily: 'Lora',
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: NaliraColors.tinta,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'MIT · Lora · Mulish',
                textAlign: TextAlign.end,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          l10n.landingFooterNote,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
