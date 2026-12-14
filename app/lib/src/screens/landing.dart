import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../lang_switch.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'auth.dart';

/// Landing on the toasted-mustard field: cream headline under the
/// edition rule, promises as a newspaper sheet in two columns split by
/// a vertical rule, plans as cream sheets.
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
    final l10n = AppLocalizations.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 900;
    return Scaffold(
      backgroundColor: VerlaColors.campo,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1060),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: wide ? 56 : 22, vertical: 28,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 24, height: 24,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: VerlaColors.mostardaViva,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: const Text('Ve',
                              style: TextStyle(
                                color: VerlaColors.campoProfundo, fontSize: 11,
                                fontWeight: FontWeight.w600,
                              )),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Verla',
                          style: TextStyle(
                            color: VerlaColors.creme,
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        _LanguagePicker(state: state),
                      ],
                    ),
                    const SizedBox(height: 26),
                    EditionRule(marker: l10n.landingKicker, onField: true),
                    const SizedBox(height: 30),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 820),
                      child: Text(
                        l10n.landingHeadline,
                        style: TextStyle(
                          color: VerlaColors.creme,
                          fontSize: wide ? 64 : 42,
                          height: 1.02,
                          letterSpacing: -1.2,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 680),
                      child: Text(
                        l10n.landingSub,
                        style: const TextStyle(
                          color: Color(0xFFE9DDBE),
                          fontSize: 17,
                          height: 1.55,
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: VerlaColors.mostardaViva,
                            foregroundColor: VerlaColors.campoProfundo,
                            minimumSize: const Size(52, 52),
                            padding:
                                const EdgeInsets.symmetric(horizontal: 26),
                          ),
                          onPressed: () => _openAuth(context, AuthMode.register),
                          child: Text(l10n.landingStart),
                        ),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: VerlaColors.creme,
                            side: const BorderSide(color: VerlaColors.creme),
                            minimumSize: const Size(52, 52),
                            padding:
                                const EdgeInsets.symmetric(horizontal: 26),
                          ),
                          onPressed: () => _openAuth(context, AuthMode.login),
                          child: Text(l10n.landingHaveAccount),
                        ),
                      ],
                    ),
                    const SizedBox(height: 54),
                    _EditionSheet(
                      wide: wide,
                      stories: [
                        ('01', l10n.landingRule1Title, l10n.landingRule1Body),
                        ('02', l10n.landingRule2Title, l10n.landingRule2Body),
                        ('03', l10n.landingRule3Title, l10n.landingRule3Body),
                      ],
                    ),
                    const SizedBox(height: 44),
                    EditionRule(marker: l10n.landingPlans, onField: true),
                    const SizedBox(height: 22),
                    if (wide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _Plan(
                              name: l10n.planFree, price: 'R\$ 0',
                              perMonth: l10n.perMonth, body: l10n.planFreeBody,
                            ),
                          ),
                          const SizedBox(width: 40),
                          Expanded(
                            child: _Plan(
                              name: l10n.planPro, price: 'R\$ 19,90',
                              perMonth: l10n.perMonth, body: l10n.planProBody,
                              highlighted: true,
                            ),
                          ),
                        ],
                      )
                    else ...[
                      _Plan(
                        name: l10n.planFree, price: 'R\$ 0',
                        perMonth: l10n.perMonth, body: l10n.planFreeBody,
                      ),
                      const SizedBox(height: 26),
                      _Plan(
                        name: l10n.planPro, price: 'R\$ 19,90',
                        perMonth: l10n.perMonth, body: l10n.planProBody,
                        highlighted: true,
                      ),
                    ],
                    const SizedBox(height: 40),
                    const EditionRule(onField: true),
                    const SizedBox(height: 14),
                    const Text(
                      'Verla — RSS · Atom · Android · Web',
                      style: TextStyle(
                        color: Color(0xFFD8C9A3), fontSize: 12,
                        fontWeight: FontWeight.w600,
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

class _LanguagePicker extends StatelessWidget {
  const _LanguagePicker({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return LangSwitch(
      localeCode: state.localeCode,
      label: l10n.language,
      onChanged: state.setLocale,
      onField: true,
    );
  }
}

/// The promises as one newspaper sheet: two headline columns split by a
/// vertical rule on wide screens, a single ruled column on the phone.
/// No stacked cards.
class _EditionSheet extends StatelessWidget {
  const _EditionSheet({required this.wide, required this.stories});

  final bool wide;
  final List<(String, String, String)> stories;

  @override
  Widget build(BuildContext context) {
    const rule = Color(0xFFD8C9A3);
    Widget story((String, String, String) item, {bool lead = false}) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.$1,
            style: tabular.copyWith(
              color: VerlaColors.acento,
              fontWeight: FontWeight.w800,
              fontSize: 13,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            item.$2,
            style: TextStyle(
              color: VerlaColors.campoProfundo,
              fontSize: lead ? 26 : 19,
              height: 1.15,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            item.$3,
            style: const TextStyle(
              color: VerlaColors.tintaSecundaria, fontSize: 13, height: 1.55,
            ),
          ),
        ],
      );
    }

    return Container(
      padding: EdgeInsets.fromLTRB(wide ? 34 : 24, 30, wide ? 34 : 24, 30),
      decoration: BoxDecoration(
        color: VerlaColors.creme,
        borderRadius: BorderRadius.circular(8),
        border: const Border(
          top: BorderSide(color: VerlaColors.mostardaViva, width: 6),
        ),
      ),
      child: wide
          ? IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: story(stories[0], lead: true)),
                  Container(
                    width: 1,
                    margin: const EdgeInsets.symmetric(horizontal: 32),
                    color: rule,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        story(stories[1]),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 22),
                          child: Divider(height: 1, color: rule),
                        ),
                        story(stories[2]),
                      ],
                    ),
                  ),
                ],
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                story(stories[0], lead: true),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 22),
                  child: Divider(height: 1, color: rule),
                ),
                story(stories[1]),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 22),
                  child: Divider(height: 1, color: rule),
                ),
                story(stories[2]),
              ],
            ),
    );
  }
}

class _Plan extends StatelessWidget {
  const _Plan({
    required this.name,
    required this.price,
    required this.perMonth,
    required this.body,
    this.highlighted = false,
  });

  final String name;
  final String price;
  final String perMonth;
  final String body;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
      decoration: BoxDecoration(
        color: VerlaColors.creme,
        borderRadius: BorderRadius.circular(8),
        border: Border(
          top: BorderSide(
            color: highlighted
                ? VerlaColors.mostardaViva
                : VerlaColors.campoProfundo,
            width: highlighted ? 6 : 3,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MarkerTab(label: name),
          const SizedBox(height: 14),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: price,
                  style: tabular.copyWith(
                    color: VerlaColors.tinta, fontSize: 24,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextSpan(
                  text: perMonth,
                  style: const TextStyle(
                    color: VerlaColors.tintaSecundaria, fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: const TextStyle(
              color: VerlaColors.tintaSecundaria, fontSize: 13, height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
