import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../core/utils/result.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/auth_providers.dart';
import '../widgets/auth_shared.dart';

/// Phase 3 view — registration (Figma `c01-3-register`; design revision
/// 2026-08-03, human-approved).
///
/// SPEC: all three consent boxes are required (T&C, privacy,
/// location/emergency — human decision 2026-08-03, API `legal_waivers`),
/// phone is optional, a duplicate account fails with a safe neutral message,
/// and the numbered focus-indicator circles (1–9) in the design are WCAG
/// focus-order annotations mapped to `FocusTraversalOrder` (nombre, correo,
/// contraseña, teléfono, T&C, privacidad, ubicación, Registrarme, link).
class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _obscurePassword = true;
  bool _termsConsent = false;
  bool _privacyConsent = false;
  bool _locationConsent = false;
  bool _consentError = false;
  bool _submitting = false;

  /// null = nothing to show; duplicate/offline = banner states.
  Failure? _bannerFailure;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return; // double-tap guard (adversarial self-attack)
    if (!_formKey.currentState!.validate()) return;
    if (!_termsConsent || !_privacyConsent || !_locationConsent) {
      // SPEC: no consent box can be skipped (API legal_waivers).
      setState(() => _consentError = true);
      return;
    }
    setState(() {
      _submitting = true;
      _bannerFailure = null;
      _consentError = false;
    });
    final result = await ref
        .read(authControllerProvider.notifier)
        .register(
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text,
          phone: _phoneController.text.trim().isEmpty
              ? null
              : _phoneController.text.trim(),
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
    final duplicate = _bannerFailure is DuplicateEmailFailure;
    return Scaffold(
      backgroundColor: AppColors.warm50,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.spaceXl),
          child: FocusTraversalGroup(
            policy: OrderedTraversalPolicy(),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Brand mark + wordmark (Figma c01-3).
                  const Row(
                    children: [
                      AuthBrandMark(),
                      SizedBox(width: AppSpacing.spaceSm),
                      Text('Cuida+', style: authBrandStyle),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.space2xl),
                  Semantics(
                    header: true,
                    child: Text(l.registerTitle, style: authTitleStyle),
                  ),
                  const SizedBox(height: AppSpacing.space2xl),
                  if (duplicate) ...[
                    AuthErrorBanner(message: l.registerDuplicateError),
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
                  // 1 — Nombre completo
                  FocusTraversalOrder(
                    order: const NumericFocusOrder(1),
                    child: TextFormField(
                      controller: _nameController,
                      textInputAction: TextInputAction.next,
                      decoration: authInputDecoration(
                        label: l.registerNameLabel,
                        hint: l.registerNameHint,
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? l.registerNameRequired
                          : null,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.spaceMd),
                  // 2 — Correo electrónico
                  FocusTraversalOrder(
                    order: const NumericFocusOrder(2),
                    child: TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      autocorrect: false,
                      textInputAction: TextInputAction.next,
                      decoration: authInputDecoration(
                        label: l.registerEmailLabel,
                        hint: l.signInEmailHint,
                      ),
                      validator: (v) =>
                          (v == null || !v.contains('@') || v.trim().isEmpty)
                          ? l.registerEmailRequired
                          : null,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.spaceMd),
                  // 3 — Contraseña ("Mostrar" toggle)
                  FocusTraversalOrder(
                    order: const NumericFocusOrder(3),
                    child: TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.next,
                      decoration: authInputDecoration(
                        label: l.signInPasswordLabel,
                        hint: l.signInPasswordHint,
                        suffix: TextButton(
                          onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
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
                      validator: (v) => switch (v) {
                        null || '' => l.registerPasswordRequired,
                        _ when v.length < 8 => l.registerPasswordTooShort,
                        _ => null,
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpacing.spaceMd),
                  // 4 — Teléfono (opcional)
                  FocusTraversalOrder(
                    order: const NumericFocusOrder(4),
                    child: TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.done,
                      decoration: authInputDecoration(
                        label: l.registerPhoneLabel,
                        hint: l.registerPhoneHint,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.spaceMd),
                  // 5 — Consentimiento: Términos y Condiciones
                  FocusTraversalOrder(
                    order: const NumericFocusOrder(5),
                    child: CheckboxListTile(
                      value: _termsConsent,
                      onChanged: (v) =>
                          setState(() => _termsConsent = v ?? false),
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: EdgeInsets.zero,
                      activeColor: AppColors.teal600,
                      checkColor: AppColors.textInverse,
                      title: Text(l.registerTerms, style: _consentStyle),
                    ),
                  ),
                  // 6 — Consentimiento: Aviso de Privacidad
                  FocusTraversalOrder(
                    order: const NumericFocusOrder(6),
                    child: CheckboxListTile(
                      value: _privacyConsent,
                      onChanged: (v) =>
                          setState(() => _privacyConsent = v ?? false),
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: EdgeInsets.zero,
                      activeColor: AppColors.teal600,
                      checkColor: AppColors.textInverse,
                      title: Text(l.registerPrivacy, style: _consentStyle),
                    ),
                  ),
                  // 7 — Consentimiento: ubicación + alertas de emergencia
                  FocusTraversalOrder(
                    order: const NumericFocusOrder(7),
                    child: CheckboxListTile(
                      value: _locationConsent,
                      onChanged: (v) =>
                          setState(() => _locationConsent = v ?? false),
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: EdgeInsets.zero,
                      activeColor: AppColors.teal600,
                      checkColor: AppColors.textInverse,
                      title: Text(
                        l.registerLocationConsent,
                        style: _consentStyle,
                      ),
                    ),
                  ),
                  if (_consentError) ...[
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        l.registerConsentError,
                        style: const TextStyle(
                          fontFamily: 'DMSans',
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                          color: AppColors.critical,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.spaceMd),
                  // The 911 disclaimer (SPEC: a visible notice).
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.spaceMd),
                    decoration: BoxDecoration(
                      color: AppColors.warm200.withValues(alpha: 0.4),
                      borderRadius: const BorderRadius.all(
                        Radius.circular(AppRadius.lg),
                      ),
                      border: Border.all(color: AppColors.warm200),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          size: 24,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: AppSpacing.spaceSm),
                        Expanded(
                          child: Text(
                            l.trustNoticeBody,
                            style: const TextStyle(
                              fontFamily: 'DMSans',
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              height: 1.4,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.spaceMd),
                  // 8 — Registrarme
                  FocusTraversalOrder(
                    order: const NumericFocusOrder(8),
                    child: FilledButton(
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
                      // The Semantics label survives the in-flight spinner so
                      // the disabled state stays announced (WCAG 4.1.2).
                      child: Semantics(
                        label: l.registerSubmit,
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
                              : Text(l.registerSubmit),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.spaceXs),
                  // 9 — ¿Ya tienes cuenta? Inicia sesión
                  FocusTraversalOrder(
                    order: const NumericFocusOrder(9),
                    child: TextButton(
                      onPressed: () => context.go('/sign-in'),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(64, 48),
                        foregroundColor: AppColors.textSecondary,
                        textStyle: const TextStyle(
                          fontFamily: 'DMSans',
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      child: Text(l.registerSignInLink),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

const _consentStyle = TextStyle(
  fontFamily: 'DMSans',
  fontSize: 16,
  fontWeight: FontWeight.w600,
  height: 1.37,
  color: AppColors.textPrimary,
);
