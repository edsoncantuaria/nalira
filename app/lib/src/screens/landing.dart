import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'auth.dart';

/// Landing on the deep toasted mustard field: my headline under the
/// edition rule, three ruled promises and my plans. No two-column hero,
/// no card grid — the page reads like the top of my edition.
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
                        const Text(
                          'Verla',
                          style: TextStyle(
                            color: VerlaColors.creme,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const Spacer(),
                        _LanguagePicker(state: state),
                      ],
                    ),
                    const SizedBox(height: 26),
                    EditionRule(dark: true, marker: l10n.landingKicker),
                    const SizedBox(height: 30),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 820),
                      child: Text(
                        l10n.landingHeadline,
                        style: TextStyle(
                          color: VerlaColors.creme,
                          fontSize: wide ? 46 : 32,
                          height: 1.04,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -1,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 680),
                      child: Text(
                        l10n.landingSub,
                        style: const TextStyle(
                          color: VerlaColors.creme,
                          fontSize: 17.5,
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
                            minimumSize: const Size(52, 54),
                            padding:
                                const EdgeInsets.symmetric(horizontal: 26),
                          ),
                          onPressed: () => _openAuth(context, AuthMode.register),
                          child: Text(l10n.landingStart),
                        ),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: VerlaColors.creme,
                            side: const BorderSide(
                                color: VerlaColors.creme, width: 1.4),
                            minimumSize: const Size(52, 54),
                            padding:
                                const EdgeInsets.symmetric(horizontal: 26),
                          ),
                          onPressed: () => _openAuth(context, AuthMode.login),
                          child: Text(l10n.landingHaveAccount),
                        ),
                      ],
                    ),
                    const SizedBox(height: 54),
                    _Promise(
                      number: '01',
                      title: l10n.landingRule1Title,
                      body: l10n.landingRule1Body,
                    ),
                    _Promise(
                      number: '02',
                      title: l10n.landingRule2Title,
                      body: l10n.landingRule2Body,
                    ),
                    _Promise(
                      number: '03',
                      title: l10n.landingRule3Title,
                      body: l10n.landingRule3Body,
                    ),
                    const SizedBox(height: 44),
                    EditionRule(dark: true, marker: l10n.landingPlans),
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
                    const EditionRule(dark: true),
                    const SizedBox(height: 14),
                    const Text(
                      'Verla — RSS · Atom · Android · Web',
                      style: TextStyle(
                        color: VerlaColors.creme, fontSize: 13,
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
    return TextButton.icon(
      style: TextButton.styleFrom(foregroundColor: VerlaColors.creme),
      icon: const Icon(Icons.language, size: 19),
      label: Text(state.localeCode.toUpperCase()),
      onPressed: () async {
        final picked = await pickOption<String>(
          context,
          title: l10n.language,
          current: state.localeCode,
          options: const [
            (value: 'en', label: 'English', icon: null),
            (value: 'pt-BR', label: 'Português (Brasil)', icon: null),
            (value: 'es', label: 'Español', icon: null),
          ],
        );
        if (picked != null) await state.setLocale(picked);
      },
    );
  }
}

class _Promise extends StatelessWidget {
  const _Promise({required this.number, required this.title, required this.body});

  final String number;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: VerlaColors.mostardaViva, width: 1.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: VerlaColors.mostardaViva,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              number,
              style: tabular.copyWith(
                color: VerlaColors.campoProfundo,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: VerlaColors.creme, fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Text(
                    body,
                    style: const TextStyle(
                      color: VerlaColors.creme, fontSize: 15.5, height: 1.5,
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
      padding: const EdgeInsets.fromLTRB(0, 18, 0, 6),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: highlighted
                ? VerlaColors.mostardaViva
                : VerlaColors.creme.withValues(alpha: 0.45),
            width: highlighted ? 5 : 1.5,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MarkerTab(label: name, dark: highlighted),
          const SizedBox(height: 14),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: price,
                  style: tabular.copyWith(
                    color: VerlaColors.creme, fontSize: 36,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                TextSpan(
                  text: perMonth,
                  style: const TextStyle(
                    color: VerlaColors.creme, fontSize: 15,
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
              color: VerlaColors.creme, fontSize: 15.5, height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
