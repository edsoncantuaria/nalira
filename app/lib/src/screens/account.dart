import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../store.dart';
import '../theme.dart';
import '../article_widgets.dart';
import '../widgets.dart';
import 'billing.dart';

/// My account: profile with photo, language, e-mail digest, password,
/// plan entry and account deletion.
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
  void dispose() {
    _name.dispose();
    super.dispose();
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
      barrierColor: VerlaColors.campoProfundo.withValues(alpha: 0.55),
      builder: (context) => Dialog(
        backgroundColor: VerlaColors.superficie,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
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
                VerlaField(
                    controller: current,
                    label: l10n.currentPassword,
                    obscure: true),
                const SizedBox(height: 12),
                VerlaField(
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
      barrierColor: VerlaColors.campoProfundo.withValues(alpha: 0.55),
      builder: (context) => Dialog(
        backgroundColor: VerlaColors.superficie,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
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
                VerlaField(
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
                          backgroundColor: VerlaColors.erro),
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
                VerlaField(controller: _name, label: l10n.name),
                const SizedBox(height: 10),
                Text(user.email, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(child: Text(l10n.language,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w700))),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.language, size: 17),
                      label: Text(widget.state.localeCode.toUpperCase()),
                      onPressed: () async {
                        final picked = await pickOption<String>(
                          context,
                          title: l10n.language,
                          current: widget.state.localeCode,
                          options: const [
                            (value: 'en', label: 'English', icon: null),
                            (value: 'pt-BR', label: 'Português (Brasil)', icon: null),
                            (value: 'es', label: 'Español', icon: null),
                          ],
                        );
                        if (picked != null) {
                          await widget.state.setLocale(picked);
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _busy ? null : _saveProfile,
                  child: Text(l10n.save),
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
                              fontSize: 14, fontWeight: FontWeight.w700)),
                    ),
                    Switch(
                      value: user.digestEnabled,
                      activeThumbColor: VerlaColors.acento,
                      onChanged: (value) => _setDigest(enabled: value),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(l10n.digestHour,
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w700)),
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
                          foregroundColor: VerlaColors.erro),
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
