import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'auth.dart';

/// Neutral landing: my headline, three ruled promises and my plans as
/// plain list rows. No card grid, no saturated field.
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
      backgroundColor: VerlaColors.superficie,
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
                            color: VerlaColors.tinta,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: const Text('Ve',
                              style: TextStyle(
                                color: Colors.white, fontSize: 11,
                                fontWeight: FontWeight.w600,
                              )),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Verla',
                          style: TextStyle(
                            color: VerlaColors.tinta,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        _LanguagePicker(state: state),
                      ],
                    ),
                    const SizedBox(height: 26),
                    EditionRule(marker: l10n.landingKicker),
                    const SizedBox(height: 30),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 820),
                      child: Text(
                        l10n.landingHeadline,
                        style: TextStyle(
                          color: VerlaColors.tinta,
                          fontSize: wide ? 36 : 28,
                          height: 1.15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 680),
                      child: Text(
                        l10n.landingSub,
                        style: const TextStyle(
                          color: VerlaColors.tintaSecundaria,
                          fontSize: 15,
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
                            minimumSize: const Size(52, 44),
                            padding:
                                const EdgeInsets.symmetric(horizontal: 26),
                          ),
                          onPressed: () => _openAuth(context, AuthMode.register),
                          child: Text(l10n.landingStart),
                        ),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(52, 44),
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
                    EditionRule(marker: l10n.landingPlans),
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
                    const EditionRule(),
                    const SizedBox(height: 14),
                    const Text(
                      'Verla — RSS · Atom · Android · Web',
                      style: TextStyle(
                        color: VerlaColors.tintaSecundaria, fontSize: 12,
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
      style: TextButton.styleFrom(foregroundColor: VerlaColors.tinta),
      icon: const Icon(Icons.language, size: 16),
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
        border: Border(top: BorderSide(color: VerlaColors.linha)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 28,
            child: Text(
              number,
              style: tabular.copyWith(
                color: VerlaColors.acento,
                fontWeight: FontWeight.w600,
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
                    color: VerlaColors.tinta, fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Text(
                    body,
                    style: const TextStyle(
                      color: VerlaColors.tintaSecundaria, fontSize: 13, height: 1.5,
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
            color: highlighted ? VerlaColors.acento : VerlaColors.linha,
            width: highlighted ? 2 : 1,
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
