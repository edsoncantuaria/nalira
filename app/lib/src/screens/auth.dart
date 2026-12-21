import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../store.dart';
import '../theme.dart';
import '../article_widgets.dart';
import '../widgets.dart';

enum AuthMode { login, register, forgot, reset }

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.state, required this.mode});

  final AppState state;
  final AuthMode mode;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  late AuthMode _mode = widget.mode;
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      switch (_mode) {
        case AuthMode.login:
          await widget.state.login(_email.text.trim(), _password.text);
        case AuthMode.register:
          await widget.state
              .register(_name.text.trim(), _email.text.trim(), _password.text);
        case AuthMode.forgot:
          await widget.state.api.forgot(_email.text.trim());
          if (mounted) showToast(context, l10n.forgotSent);
        case AuthMode.reset:
          await widget.state.api
              .reset(widget.state.resetToken ?? '', _password.text);
          widget.state.resetToken = null;
          if (mounted) {
            showToast(context, l10n.resetDone);
            setState(() => _mode = AuthMode.login);
          }
      }
      if (mounted && widget.state.signedIn) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } on Exception catch (error) {
      if (mounted) showToast(context, errorMessage(context, error), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = switch (_mode) {
      AuthMode.login => l10n.authLoginTitle,
      AuthMode.register => l10n.authRegisterTitle,
      AuthMode.forgot => l10n.authForgotTitle,
      AuthMode.reset => l10n.authResetTitle,
    };
    final action = switch (_mode) {
      AuthMode.login => l10n.login,
      AuthMode.register => l10n.register,
      AuthMode.forgot => l10n.sendReset,
      AuthMode.reset => l10n.authResetTitle,
    };
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          tooltip: l10n.back,
                          icon: const Icon(Icons.arrow_back),
                          onPressed: () => Navigator.of(context).maybePop(),
                        ),
                        const Text(
                          'Nalira',
                          style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w600,
                            color: NaliraColors.tinta,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    EditionRule(marker: l10n.landingKicker),
                    const SizedBox(height: 22),
                    Text(title,
                        style: Theme.of(context).textTheme.headlineLarge),
                    const SizedBox(height: 24),
                    if (_mode == AuthMode.register) ...[
                      NaliraField(
                        controller: _name, label: l10n.name,
                        autofillHints: const [AutofillHints.name],
                      ),
                      const SizedBox(height: 14),
                    ],
                    if (_mode != AuthMode.reset) ...[
                      NaliraField(
                        controller: _email, label: l10n.email,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                      ),
                      const SizedBox(height: 14),
                    ],
                    if (_mode != AuthMode.forgot)
                      NaliraField(
                        controller: _password,
                        label: _mode == AuthMode.reset
                            ? l10n.newPassword
                            : l10n.password,
                        obscure: true,
                        autofillHints: const [AutofillHints.password],
                        onSubmitted: (_) => _busy ? null : _submit(),
                      ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _busy ? null : _submit,
                        child: Text(_busy ? l10n.loading : action),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 4,
                      children: [
                        if (_mode == AuthMode.login) ...[
                          TextButton(
                            onPressed: () =>
                                setState(() => _mode = AuthMode.register),
                            child: Text(l10n.register),
                          ),
                          TextButton(
                            onPressed: () =>
                                setState(() => _mode = AuthMode.forgot),
                            child: Text(l10n.forgot),
                          ),
                        ],
                        if (_mode == AuthMode.register ||
                            _mode == AuthMode.forgot)
                          TextButton(
                            onPressed: () =>
                                setState(() => _mode = AuthMode.login),
                            child: Text(l10n.landingHaveAccount),
                          ),
                      ],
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
