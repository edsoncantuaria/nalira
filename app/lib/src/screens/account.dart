import 'dart:convert';

import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../article_widgets.dart';
import '../download.dart';
import '../lang_switch.dart';
import '../widgets.dart';
import 'billing.dart';

/// My account: profile with photo, language, e-mail digest, reading
/// report, data export, plan entry and account deletion.
class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key, required this.state});

  final AppState state;

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  late final _name =
      TextEditingController(text: widget.state.user?.name ?? '');
  late String _avatar = widget.state.user?.avatar ?? '';
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await widget.state.loadStats();
      } on Exception {
        // The report stays empty; the rest of the account still works.
      }
    });
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _exportData() async {
    final l10n = AppLocalizations.of(context);
    try {
      final res = await widget.state.api.get('/api/export');
      final saved = await downloadFile(
        'nalira-dados.json',
        const JsonEncoder.withIndent('  ').convert(res),
        mime: 'application/json',
      );
      if (mounted) showToast(context, l10n.exportDone(saved ?? 'nalira-dados.json'));
    } on Exception catch (error) {
      if (mounted) showToast(context, errorMessage(context, error), error: true);
    }
  }

  Future<void> _saveProfile() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      await widget.state.api.patch('/api/auth/me', {
        'name': _name.text.trim(),
        'avatar': _avatar,
        'locale': widget.state.localeCode,
      });
      await widget.state.refreshMe();
      if (mounted) showToast(context, l10n.saved);
    } on Exception catch (error) {
      if (mounted) showToast(context, errorMessage(context, error), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _setDigest({bool? enabled, int? hour}) async {
    final user = widget.state.user!;
    try {
      await widget.state.api.patch('/api/auth/me', {
        'digestEnabled': enabled ?? user.digestEnabled,
        'digestHour': hour ?? user.digestHour,
      });
      await widget.state.refreshMe();
    } on Exception catch (error) {
      if (mounted) showToast(context, errorMessage(context, error), error: true);
    }
  }

  Future<void> _sendDigestNow() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final res = await widget.state.api.post('/api/digest/send');
      if (mounted) {
        showToast(context, l10n.digestSent((res['articles'] as num).toInt()));
      }
    } on Exception catch (error) {
      if (mounted) showToast(context, errorMessage(context, error), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _changePassword() async {
    final l10n = AppLocalizations.of(context);
    final current = TextEditingController();
    final next = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: NaliraColors.tinta.withValues(alpha: 0.45),
      builder: (context) => Dialog(
        backgroundColor: NaliraColors.superficie,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const EditionRule(),
                const SizedBox(height: 16),
                Text(l10n.changePassword,
                    style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 16),
                NaliraField(
                    controller: current,
                    label: l10n.currentPassword,
                    obscure: true),
                const SizedBox(height: 12),
                NaliraField(
                    controller: next, label: l10n.newPassword, obscure: true),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: Text(l10n.cancel),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: Text(l10n.changePassword),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (confirmed != true) return;
    try {
      final res = await widget.state.api.post('/api/auth/change-password', {
        'currentPassword': current.text,
        'newPassword': next.text,
      });
      widget.state.api.token = res['token'] as String?;
      if (mounted) showToast(context, l10n.passwordChanged);
    } on Exception catch (error) {
      if (mounted) showToast(context, errorMessage(context, error), error: true);
    }
  }

  Future<void> _deleteAccount() async {
    final l10n = AppLocalizations.of(context);
    final password = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: NaliraColors.tinta.withValues(alpha: 0.45),
      builder: (context) => Dialog(
        backgroundColor: NaliraColors.superficie,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const EditionRule(),
                const SizedBox(height: 16),
                Text(l10n.deleteAccount,
                    style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 8),
                Text(l10n.deleteAccountConfirm,
                    style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 16),
                NaliraField(
                    controller: password, label: l10n.password, obscure: true),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: Text(l10n.cancel),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      style: FilledButton.styleFrom(
                          backgroundColor: NaliraColors.erro),
                      onPressed: () => Navigator.pop(context, true),
                      child: Text(l10n.deleteAccount),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (confirmed != true) return;
    try {
      await widget.state.api
          .delete('/api/auth/me', {'password': password.text});
      await widget.state.signOut();
    } on Exception catch (error) {
      if (mounted) showToast(context, errorMessage(context, error), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        final user = widget.state.user;
        if (user == null) return const SizedBox.shrink();
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              children: [
                Text(l10n.accountTitle,
                    style: Theme.of(context).textTheme.headlineLarge),
                const SizedBox(height: 14),
                EditionRule(marker: '${l10n.currentPlan}: ${user.plan}'),
                const SizedBox(height: 20),
                MarkerTab(label: l10n.profile, icon: Icons.person_outline),
                const SizedBox(height: 14),
                PhotoField(
                  photo: _avatar,
                  name: user.name,
                  label: l10n.avatar,
                  onChanged: (value) => setState(() => _avatar = value),
                ),
                const SizedBox(height: 14),
                NaliraField(controller: _name, label: l10n.name),
                const SizedBox(height: 10),
                Text(user.email, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(child: Text(l10n.language,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w600))),
                    LangSwitch(
                      localeCode: widget.state.localeCode,
                      label: l10n.language,
                      onChanged: widget.state.setLocale,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _busy ? null : _saveProfile,
                  child: Text(l10n.save),
                ),
                const SizedBox(height: 30),
                MarkerTab(label: l10n.reportTitle, icon: Icons.insights_outlined),
                const SizedBox(height: 12),
                _ReadingReport(stats: widget.state.stats),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _exportData,
                      icon: const Icon(Icons.data_object, size: 17),
                      label: Text(l10n.exportData),
                    ),
                    OutlinedButton.icon(
                      onPressed: () async {
                        try {
                          final xml = await widget.state.exportOpml();
                          final saved = await downloadFile(
                              'nalira-fontes.opml', xml, mime: 'text/x-opml');
                          if (mounted) {
                            showToast(context,
                                l10n.opmlExported(saved ?? 'nalira-fontes.opml'));
                          }
                        } on Exception catch (error) {
                          if (mounted) {
                            showToast(context, errorMessage(context, error),
                                error: true);
                          }
                        }
                      },
                      icon: const Icon(Icons.file_download_outlined, size: 17),
                      label: Text(l10n.opmlExport),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                MarkerTab(label: l10n.digestTitle, icon: Icons.mail_outline),
                const SizedBox(height: 10),
                Text(l10n.digestBody,
                    style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(l10n.digestOn,
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w600)),
                    ),
                    Switch(
                      value: user.digestEnabled,
                      onChanged: (value) => _setDigest(enabled: value),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(l10n.digestHour,
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w600)),
                    ),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.schedule, size: 17),
                      label: Text(
                        '${user.digestHour.toString().padLeft(2, '0')}:00 UTC',
                        style: tabular,
                      ),
                      onPressed: () async {
                        final picked = await pickOption<int>(
                          context,
                          title: l10n.digestHour,
                          current: user.digestHour,
                          options: [
                            for (var hour = 0; hour < 24; hour++)
                              (
                                value: hour,
                                label:
                                    '${hour.toString().padLeft(2, '0')}:00 UTC',
                                icon: null,
                              ),
                          ],
                        );
                        if (picked != null) await _setDigest(hour: picked);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _busy ? null : _sendDigestNow,
                  icon: const Icon(Icons.send_outlined, size: 17),
                  label: Text(l10n.digestSendNow),
                ),
                const SizedBox(height: 30),
                MarkerTab(label: l10n.billingTitle, icon: Icons.receipt_long_outlined),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => BillingScreen(state: widget.state),
                    ),
                  ),
                  icon: const Icon(Icons.credit_card_outlined, size: 17),
                  label: Text(l10n.billingTitle),
                ),
                const SizedBox(height: 30),
                const EditionRule(),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    TextButton.icon(
                      onPressed: _changePassword,
                      icon: const Icon(Icons.lock_outline, size: 17),
                      label: Text(l10n.changePassword),
                    ),
                    TextButton.icon(
                      onPressed: () => widget.state.signOut(),
                      icon: const Icon(Icons.logout, size: 17),
                      label: Text(l10n.signOut),
                    ),
                    TextButton.icon(
                      style: TextButton.styleFrom(
                          foregroundColor: NaliraColors.erro),
                      onPressed: _deleteAccount,
                      icon: const Icon(Icons.delete_outline, size: 17),
                      label: Text(l10n.deleteAccount),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The reading report: totals and the last seven days of collected and
/// read stories, drawn with plain bars.
class _ReadingReport extends StatelessWidget {
  const _ReadingReport({required this.stats});

  final ReadingStats? stats;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = stats;
    if (s == null) {
      return Text(l10n.reportUnavailable,
          style: Theme.of(context).textTheme.bodySmall);
    }
    final maxDay = [
      for (final day in s.last7) day.collected,
    ].fold<int>(1, (a, b) => a > b ? a : b);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: NaliraColors.leitura,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: NaliraColors.linha),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _stat(context, l10n.reportRead, s.read, s.articles),
              _stat(context, l10n.reportUnread, s.unread, s.articles),
              _stat(context, l10n.reportFavorites, s.favorites, s.articles),
              _stat(context, l10n.reportOffline, s.offline, s.articles),
            ],
          ),
          const SizedBox(height: 14),
          Text(l10n.reportLast7, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 8),
          SizedBox(
            height: 64,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final day in s.last7) ...[
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: Container(
                              width: 14,
                              height: maxDay == 0
                                  ? 2
                                  : 6 + 54 * day.collected / maxDay,
                              color: NaliraColors.indigo
                                  .withValues(alpha: 0.35),
                            ),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Container(
                          width: 14,
                          height: day.read == 0 ? 2 : (6 + 54 * day.read / maxDay).clamp(4.0, 56.0),
                          color: NaliraColors.acento,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _legend(context, NaliraColors.indigo.withValues(alpha: 0.35), l10n.reportCollected),
              const SizedBox(width: 14),
              _legend(context, NaliraColors.acento, l10n.reportReadLabel),
            ],
          ),
          const SizedBox(height: 12),
          if (s.topics.isNotEmpty)
            for (final topic in s.topics.take(5))
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(topic.topic,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall),
                    ),
                    Expanded(
                      flex: 5,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(1.5),
                        child: SizedBox(
                          height: 8,
                          child: Stack(
                            children: [
                              Container(color: NaliraColors.linha),
                              FractionallySizedBox(
                                widthFactor: topic.total == 0
                                    ? 0
                                    : topic.read / topic.total,
                                child: Container(color: NaliraColors.acento),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${topic.read}/${topic.total}',
                      style: tabular.merge(Theme.of(context).textTheme.bodySmall),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  Widget _stat(BuildContext context, String label, int value, int total) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$value',
              style: const TextStyle(
                  fontFamily: 'Lora',
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: NaliraColors.tinta)),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }

  Widget _legend(BuildContext context, Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(1.5))),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
