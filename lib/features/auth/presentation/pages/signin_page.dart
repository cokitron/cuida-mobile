import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../core/utils/result.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/auth_providers.dart';
import '../widgets/auth_shared.dart';

/// Phase 2, view 5 — sign-in (Figma `c01-2-login-default`, error state
/// `c01-2-login-error`; design revision 2026-08-01).
///
/// SPEC overrides: the error banner is neutral ("Correo o contraseña
/// incorrectos") — it must never reveal which field failed; "Entrar" sits on
/// the 56dp senior floor (design 52).
class SignInPage extends ConsumerStatefulWidget {
  const SignInPage({super.key});

  @override
  ConsumerState<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends ConsumerState<SignInPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _submitting = false;

  /// null = nothing to show; invalid/offline = banner states.
  Failure? _bannerFailure;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return; // double-tap guard (adversarial self-attack)
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _submitting = true;
      _bannerFailure = null;
    });
    final result = await ref
        .read(authControllerProvider.notifier)
        .signIn(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
    if (!mounted) return;
    setState(() => _submitting = false);
    switch (result) {
      case Ok():
        context.go('/home'); // guard also lands here
      case Err(:final failure):
        setState(() => _bannerFailure = failure);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final offline = _bannerFailure is NetworkFailure;
    final invalid = _bannerFailure is InvalidCredentialsFailure;
    return Scaffold(
      backgroundColor: AppColors.warm50,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.spaceXl),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Brand mark + wordmark (Figma c01-2).
                const Row(
                  children: [
                    AuthBrandMark(),
                    SizedBox(width: AppSpacing.spaceSm),
                    Text('Cuida+', style: authBrandStyle),
                  ],
                ),
                const SizedBox(height: AppSpacing.space2xl),
                Text(l.signInTitle, style: authTitleStyle),
                const SizedBox(height: AppSpacing.spaceXs),
                Text(l.signInSubtitle, style: authSubtitleStyle),
                const SizedBox(height: AppSpacing.space2xl),
                if (invalid) ...[
                  AuthErrorBanner(message: l.signInErrorInvalid),
                  const SizedBox(height: AppSpacing.spaceMd),
                ],
                if (offline) ...[
                  AuthOfflineBanner(
                    title: l.signInErrorOfflineTitle,
                    body: l.signInErrorOfflineBody,
                    retryLabel: l.signInRetry,
                    onRetry: _submit,
                  ),
                  const SizedBox(height: AppSpacing.spaceMd),
                ],
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  textInputAction: TextInputAction.next,
                  decoration: authInputDecoration(
                    label: l.signInEmailLabel,
                    hint: l.signInEmailHint,
                  ),
                  validator: (v) => (v == null || !v.contains('@'))
                      ? l.signInEmailLabel
                      : null,
                ),
                const SizedBox(height: AppSpacing.spaceMd),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  decoration: authInputDecoration(
                    label: l.signInPasswordLabel,
                    hint: l.signInPasswordHint,
                    error: invalid,
                    suffix: TextButton(
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.teal500,
                        minimumSize: const Size(48, 48),
                        textStyle: const TextStyle(
                          fontFamily: 'DMSans',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      child: Text(
                        _obscurePassword ? l.signInShow : l.signInHide,
                      ),
                    ),
                  ),
                  validator: (v) =>
                      (v == null || v.isEmpty) ? l.signInPasswordLabel : null,
                ),
                const SizedBox(height: AppSpacing.spaceXs),
                // Recovery is a later phase — help stub for now.
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => context.go('/help'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.teal500,
                      minimumSize: const Size(48, 48),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.spaceSm,
                      ),
                      textStyle: const TextStyle(
                        fontFamily: 'DMSans',
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: Text(l.signInForgot),
                  ),
                ),
                const SizedBox(height: AppSpacing.spaceMd),
                FilledButton(
                  onPressed: _submitting ? null : _submit,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(TouchTargets.senior),
                    shape: const StadiumBorder(),
                    textStyle: const TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  // The Semantics label survives the in-flight spinner so the
                  // disabled state stays announced (WCAG 4.1.2).
                  child: Semantics(
                    label: l.signInSubmit,
                    button: true,
                    enabled: !_submitting,
                    child: ExcludeSemantics(
                      child: _submitting
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 3,
                                color: AppColors.textInverse,
                              ),
                            )
                          : Text(l.signInSubmit),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.spaceXl),
                // Registration (design c01-3).
                TextButton(
                  onPressed: () => context.go('/sign-up'),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(64, 48),
                    foregroundColor: AppColors.textSecondary,
                    textStyle: const TextStyle(
                      fontFamily: 'DMSans',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: Text(l.signInRegister),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
