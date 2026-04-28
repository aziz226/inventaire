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

class SignupPage extends ConsumerStatefulWidget {
  const SignupPage({super.key});

  @override
  ConsumerState<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends ConsumerState<SignupPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscure = true;
  bool _agree = false;
  bool _submitting = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_agree) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _submitting = true);
    try {
      final res = await ref.read(authRepositoryProvider).signUp(
            email: _email.text.trim(),
            password: _password.text,
            fullName: _name.text.trim(),
          );
      if (!mounted) return;
      // Si la session est active directement (confirmation e-mail désactivée),
      // on va au dashboard. Sinon on informe l'utilisateur.
      if (res.session != null) {
        context.go(Routes.dashboard);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Compte créé. Vérifiez votre e-mail pour confirmer votre adresse.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        context.go(Routes.login);
      }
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
      title: 'Créez votre compte',
      subtitle: 'Quelques minutes suffisent pour démarrer.',
      body: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              label: 'Nom complet',
              hintText: 'Jeanne Dupont',
              prefixIcon: Icons.person_outline,
              controller: _name,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Champ requis'
                  : null,
            ),
            const SizedBox(height: AppSpacing.s16),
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
              hintText: 'Choisissez un mot de passe fort',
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
            const SizedBox(height: AppSpacing.s16),
            AppTextField(
              label: 'Confirmer le mot de passe',
              hintText: 'Répétez votre mot de passe',
              prefixIcon: Icons.lock_outline,
              controller: _confirm,
              obscureText: _obscure,
              validator: (v) => v != _password.text
                  ? 'Les mots de passe ne correspondent pas'
                  : null,
            ),
            const SizedBox(height: AppSpacing.s12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  value: _agree,
                  onChanged: (v) => setState(() => _agree = v ?? false),
                  activeColor: AppColors.primary,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.s12),
                    child: Text.rich(
                      TextSpan(
                        style: AppTextStyles.body,
                        children: [
                          const TextSpan(text: "J'accepte les "),
                          TextSpan(
                            text: 'CGU & Politique de confidentialité',
                            style: AppTextStyles.subtitle
                                .copyWith(color: AppColors.primary),
                          ),
                          const TextSpan(text: '.'),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s16),
            PrimaryButton(
              label: 'Créer le compte',
              loading: _submitting,
              onPressed: _agree ? _submit : null,
            ),
            const SizedBox(height: AppSpacing.s24),
            const SocialLoginRow(),
          ],
        ),
      ),
      footer: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Vous avez déjà un compte ? ', style: AppTextStyles.body),
          GestureDetector(
            onTap: () => context.go(Routes.login),
            child: Text(
              'Se connecter',
              style: AppTextStyles.subtitle
                  .copyWith(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }
}
