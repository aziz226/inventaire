import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../routing/routes.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../../../../shared/widgets/inputs/app_text_field.dart';
import '../layouts/auth_layout.dart';
import '../providers/auth_providers.dart';
import '../widgets/social_login_row.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _remember = true;
  bool _submitting = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _submitting = true);
    try {
      await ref.read(authRepositoryProvider).signIn(
            email: _email.text.trim(),
            password: _password.text,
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

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.danger,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: 'Bon retour parmi nous',
      subtitle: 'Connectez-vous pour gérer votre activité.',
      body: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              label: 'E-mail',
              hintText: 'vous@exemple.com',
              prefixIcon: Icons.mail_outline,
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              validator: (v) => (v == null || !v.contains('@'))
                  ? 'Saisissez un e-mail valide'
                  : null,
            ),
            const SizedBox(height: AppSpacing.s16),
            AppTextField(
              label: 'Mot de passe',
              hintText: 'Saisissez votre mot de passe',
              prefixIcon: Icons.lock_outline,
              controller: _password,
              obscureText: _obscure,
              suffixIcon: IconButton(
                icon: Icon(_obscure
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
              validator: (v) => (v == null || v.length < 6)
                  ? 'Au moins 6 caractères'
                  : null,
            ),
            const SizedBox(height: AppSpacing.s12),
            Row(
              children: [
                Checkbox(
                  value: _remember,
                  onChanged: (v) => setState(() => _remember = v ?? false),
                  activeColor: AppColors.primary,
                ),
                Text('Se souvenir de moi', style: AppTextStyles.body),
                const Spacer(),
                TextButton(
                  onPressed: () => context.go(Routes.forgotPassword),
                  child: const Text('Mot de passe oublié ?'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s16),
            PrimaryButton(
              label: 'Se connecter',
              loading: _submitting,
              onPressed: _submit,
            ),
            const SizedBox(height: AppSpacing.s24),
            const SocialLoginRow(),
          ],
        ),
      ),
      footer: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Pas encore de compte ? ', style: AppTextStyles.body),
          GestureDetector(
            onTap: () => context.go(Routes.signup),
            child: Text(
              "S'inscrire",
              style: AppTextStyles.subtitle
                  .copyWith(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }
}
