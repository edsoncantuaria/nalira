import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../article_widgets.dart';
import '../widgets.dart';

/// My plan and payments: provider choice, 1–12 installments and paying
/// part now with the rest later, all in own components.
class BillingScreen extends StatefulWidget {
  const BillingScreen({super.key, required this.state});

  final AppState state;

  @override
  State<BillingScreen> createState() => _BillingScreenState();
}

class _BillingScreenState extends State<BillingScreen> {
  String _provider = 'pix';
  int _installments = 1;
  bool _payPart = false;
  final _amount = TextEditingController(text: '10,00');
  bool _busy = false;
  String? _pixPayload;
  String? _checkoutUrl;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await widget.state.loadPayments();
      } on Exception {
        // History stays empty; checkout still explains provider state.
      }
    });
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  int? get _amountCents {
    if (!_payPart) return null;
    final parsed = double.tryParse(_amount.text.replaceAll(',', '.'));
    if (parsed == null) return -1;
    return (parsed * 100).round();
  }

  Future<void> _checkout() async {
    final l10n = AppLocalizations.of(context);
    final amount = _amountCents;
    if (amount != null && (amount < 100 || amount > 1990)) {
      showToast(context, l10n.errorInvalidData, error: true);
      return;
    }
    setState(() {
      _busy = true;
      _pixPayload = null;
      _checkoutUrl = null;
    });
    try {
      final res = await widget.state.api.post('/api/billing/checkout', {
        'provider': _provider,
        'plan': 'pro',
        'installments': _installments,
        'amountCents': ?amount,
      });
      final payment = Payment.fromJson(res['payment'] as Json);
      setState(() {
        _pixPayload = payment.pixPayload.isEmpty ? null : payment.pixPayload;
        _checkoutUrl = payment.checkoutUrl.isEmpty ? null : payment.checkoutUrl;
      });
      await widget.state.loadPayments();
    } on Exception catch (error) {
      if (mounted) showToast(context, errorMessage(context, error), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _payRemainder(Payment payment) async {
    final l10n = AppLocalizations.of(context);
    try {
      final res = await widget.state.api
          .post('/api/billing/payments/${payment.id}/pay-remainder');
      setState(() => _pixPayload = res['pixPayload'] as String?);
      if (mounted) showToast(context, l10n.pixCopy);
    } on Exception catch (error) {
      if (mounted) showToast(context, errorMessage(context, error), error: true);
    }
  }

  String _providerLabel(String provider) => switch (provider) {
        'pix' => 'Pix',
        'mercadopago' => 'Mercado Pago',
        _ => 'Stripe',
      };

  String _statusLabel(BuildContext context, String status) {
    final l10n = AppLocalizations.of(context);
    return switch (status) {
      'paid' => l10n.paymentPaid,
      'partially_paid' => l10n.paymentPartial,
      _ => l10n.paymentPending,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: VerlaColors.superficie,
        surfaceTintColor: Colors.transparent,
        title: Text(l10n.billingTitle,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.state,
          builder: (context, _) {
            final user = widget.state.user;
            return SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        EditionRule(
                          marker:
                              '${l10n.currentPlan}: ${user?.plan ?? 'free'}',
                        ),
                        const SizedBox(height: 20),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _PlanBox(
                                name: l10n.planFree, price: 'R\$ 0',
                                perMonth: l10n.perMonth,
                                body: l10n.planFreeBody,
                                current: user?.plan == 'free',
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: _PlanBox(
                                name: l10n.planPro, price: 'R\$ 19,90',
                                perMonth: l10n.perMonth,
                                body: l10n.planProBody,
                                current: user?.plan == 'pro',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Text(l10n.payWith,
                            style: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final provider
                                in ['pix', 'mercadopago', 'stripe'])
                              _Choice(
                                label: _providerLabel(provider),
                                selected: _provider == provider,
                                onTap: () =>
                                    setState(() => _provider = provider),
                              ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            Expanded(
                              child: Text(l10n.installments,
                                  style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700)),
                            ),
                            OutlinedButton(
                              onPressed: () async {
                                final picked = await pickOption<int>(
                                  context,
                                  title: l10n.installments,
                                  current: _installments,
                                  options: [
                                    for (var i = 1; i <= 12; i++)
                                      (
                                        value: i,
                                        label: l10n.installmentsValue(i),
                                        icon: null,
                                      ),
                                  ],
                                );
                                if (picked != null) {
                                  setState(() => _installments = picked);
                                }
                              },
                              child: Text(l10n.installmentsValue(_installments),
                                  style: tabular),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: Text(l10n.payPartNow,
                                  style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700)),
                            ),
                            Switch(
                              value: _payPart,
                              activeThumbColor: VerlaColors.acento,
                              onChanged: (value) =>
                                  setState(() => _payPart = value),
                            ),
                          ],
                        ),
                        if (_payPart) ...[
                          const SizedBox(height: 8),
                          VerlaField(
                            controller: _amount,
                            label: l10n.amountNow,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                          ),
                        ],
                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: _busy ? null : _checkout,
                            child: Text(_busy ? l10n.loading : l10n.checkout),
                          ),
                        ),
                        if (_checkoutUrl != null) ...[
                          const SizedBox(height: 14),
                          OutlinedButton.icon(
                            onPressed: () => launchUrl(
                              Uri.parse(_checkoutUrl!),
                              mode: LaunchMode.externalApplication,
                            ),
                            icon: const Icon(Icons.open_in_new, size: 16),
                            label: Text(l10n.openCheckout),
                          ),
                        ],
                        if (_pixPayload != null) ...[
                          const SizedBox(height: 18),
                          MarkerTab(label: l10n.pixCopy, icon: Icons.qr_code_2),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: VerlaColors.superficie,
                              border: Border.all(color: VerlaColors.linha),
                              borderRadius: BorderRadius.circular(7),
                            ),
                            child: SelectableText(
                              _pixPayload!,
                              style: const TextStyle(
                                  fontSize: 12.5, height: 1.5),
                            ),
                          ),
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            onPressed: () async {
                              await Clipboard.setData(
                                  ClipboardData(text: _pixPayload!));
                              if (context.mounted) {
                                showToast(context, l10n.copied);
                              }
                            },
                            icon: const Icon(Icons.copy_outlined, size: 16),
                            label: Text(l10n.copy),
                          ),
                        ],
                        const SizedBox(height: 30),
                        MarkerTab(
                            label: l10n.paymentsHistory,
                            icon: Icons.receipt_long_outlined),
                        const SizedBox(height: 8),
                        if (widget.state.payments.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            child: Text(l10n.noPayments,
                                style: Theme.of(context).textTheme.bodyMedium),
                          )
                        else
                          for (final payment in widget.state.payments)
                            Container(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 11),
                              decoration: const BoxDecoration(
                                border: Border(
                                    bottom:
                                        BorderSide(color: VerlaColors.linha)),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    payment.status == 'paid'
                                        ? Icons.check_circle_outline
                                        : payment.status == 'partially_paid'
                                            ? Icons.timelapse_outlined
                                            : Icons.schedule_outlined,
                                    size: 19,
                                    color: payment.status == 'paid'
                                        ? VerlaColors.ok
                                        : VerlaColors.aviso,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${_providerLabel(payment.provider)} · '
                                          '${l10n.installmentsValue(payment.installments)} · '
                                          '${_statusLabel(context, payment.status)}',
                                          style: const TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w700),
                                        ),
                                        Text(
                                          '${money(payment.paidCents)} / '
                                          '${money(payment.amountCents)} · '
                                          '${l10n.remaining}: '
                                          '${money(payment.remainingCents)}',
                                          style: tabular.merge(
                                              Theme.of(context)
                                                  .textTheme
                                                  .bodySmall),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (payment.remainingCents > 0)
                                    TextButton(
                                      onPressed: () => _payRemainder(payment),
                                      child: Text(l10n.payRemainder),
                                    ),
                                ],
                              ),
                            ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _PlanBox extends StatelessWidget {
  const _PlanBox({
    required this.name,
    required this.price,
    required this.perMonth,
    required this.body,
    required this.current,
  });

  final String name;
  final String price;
  final String perMonth;
  final String body;
  final bool current;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: VerlaColors.superficie,
        border: Border.all(
          color: current ? VerlaColors.acento : VerlaColors.linha,
          width: current ? 1.6 : 1,
        ),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MarkerTab(label: name),
          const SizedBox(height: 12),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: price,
                  style: tabular.copyWith(
                    fontSize: 24, fontWeight: FontWeight.w800,
                    color: VerlaColors.tinta,
                  ),
                ),
                TextSpan(
                  text: perMonth,
                  style: const TextStyle(
                    fontSize: 13, color: VerlaColors.tintaSecundaria,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(body,
              style: const TextStyle(fontSize: 13, height: 1.5)),
        ],
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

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
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
              fontSize: 13.5, fontWeight: FontWeight.w700,
              color: selected ? VerlaColors.tinta : VerlaColors.tintaSecundaria,
            ),
          ),
        ),
      ),
    );
  }
}
