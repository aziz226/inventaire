import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../routing/routes.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../layouts/auth_layout.dart';
import '../providers/auth_providers.dart';

class OtpPage extends ConsumerStatefulWidget {
  const OtpPage({super.key, this.email});

  /// E-mail pour lequel on vérifie le code (passé via ?email=…).
  final String? email;

  @override
  ConsumerState<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends ConsumerState<OtpPage> {
  static const _length = 6;
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(_length, (_) => TextEditingController());
    _focusNodes = List.generate(_length, (_) => FocusNode());
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String get _code => _controllers.map((c) => c.text).join();

  void _handleChange(int i, String value) {
    if (value.isNotEmpty && i < _length - 1) {
      _focusNodes[i + 1].requestFocus();
    } else if (value.isEmpty && i > 0) {
      _focusNodes[i - 1].requestFocus();
    }
    setState(() {});
  }

  Future<void> _submit() async {
    final email = widget.email;
    if (email == null || email.isEmpty) {
      _showError(
          'Adresse e-mail manquante. Recommence depuis « Mot de passe oublié ».');
      return;
    }
    setState(() => _submitting = true);
    try {
      await ref.read(authRepositoryProvider).verifyRecoveryOtp(
            email: email,
            token: _code,
          );
      if (!mounted) return;
      context.go(Routes.dashboard);
    } on AuthException catch (e) {
      if (!mounted) return;
      _showError(e.message);
    } catch (e) {
      if (!mounted) return;
      _showError('Erreur inattendue : $e');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _resend() async {
    final email = widget.email;
    if (email == null || email.isEmpty) return;
    try {
      await ref.read(authRepositoryProvider).sendPasswordReset(email);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nouveau code envoyé.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      _showError(e.message);
    }
  }

  void _showError(String m) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(m),
        backgroundColor: AppColors.danger,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final complete = _code.length == _length;

    return AuthLayout(
      title: 'Vérifiez votre e-mail',
      subtitle: widget.email == null || widget.email!.isEmpty
          ? 'Nous avons envoyé un code à 6 chiffres à votre adresse. Saisissez-le ci-dessous.'
          : 'Code envoyé à ${widget.email}. Saisissez-le ci-dessous.',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 0; i < _length; i++)
                _OtpBox(
                  controller: _controllers[i],
                  focusNode: _focusNodes[i],
                  onChanged: (v) => _handleChange(i, v),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.s24),
          PrimaryButton(
            label: 'Vérifier',
            loading: _submitting,
            onPressed: complete ? _submit : null,
          ),
          const SizedBox(height: AppSpacing.s16),
          Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Code non reçu ? ', style: AppTextStyles.body),
                TextButton(
                  onPressed: _resend,
                  child: const Text('Renvoyer le code'),
                ),
              ],
            ),
          ),
        ],
      ),
      footer: GestureDetector(
        onTap: () => context.go(Routes.login),
        child: Text(
          'Retour à la connexion',
          style: AppTextStyles.subtitle.copyWith(color: AppColors.primary),
        ),
      ),
    );
  }
}

class _OtpBox extends StatelessWidget {
  const _OtpBox({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 52,
      height: 56,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 1,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: AppTextStyles.h3,
        decoration: InputDecoration(
          counterText: '',
          contentPadding: EdgeInsets.zero,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.r8),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.r8),
            borderSide:
                const BorderSide(color: AppColors.primary, width: 1.5),
          ),
        ),
      ),
    );
  }
}
