import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/models/contact.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../../../../shared/widgets/inputs/app_text_field.dart';
import '../../../../shared/widgets/page_header.dart';
import '../providers/contacts_providers.dart';

class ContactFormPage extends ConsumerStatefulWidget {
  const ContactFormPage({super.key, required this.kind, this.id});

  final ContactKind kind;
  final String? id;

  @override
  ConsumerState<ContactFormPage> createState() => _ContactFormPageState();
}

class _ContactFormPageState extends ConsumerState<ContactFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _phone;
  late final TextEditingController _company;
  late final TextEditingController _city;
  late final TextEditingController _country;

  bool get _isEditing => widget.id != null;
  String get _basePath =>
      widget.kind == ContactKind.customer ? '/customers' : '/suppliers';
  String get _label =>
      widget.kind == ContactKind.customer ? 'Clients' : 'Fournisseurs';
  String get _singular =>
      widget.kind == ContactKind.customer ? 'client' : 'fournisseur';

  @override
  void initState() {
    super.initState();
    final existing = _isEditing
        ? ref.read(contactByIdProvider((kind: widget.kind, id: widget.id!)))
        : null;
    _name = TextEditingController(text: existing?.name ?? '');
    _email = TextEditingController(text: existing?.email ?? '');
    _phone = TextEditingController(text: existing?.phone ?? '');
    _company = TextEditingController(text: existing?.company ?? '');
    _city = TextEditingController(text: existing?.city ?? '');
    _country = TextEditingController(text: existing?.country ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _company.dispose();
    _city.dispose();
    _country.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final repo = ref.read(contactsRepositoryProvider);

    try {
      if (_isEditing) {
        final existing = ref.read(
            contactByIdProvider((kind: widget.kind, id: widget.id!)))!;
        await repo.update(existing.copyWith(
          name: _name.text.trim(),
          email: _email.text.trim(),
          phone: _phone.text.trim(),
          company: _company.text.trim(),
          city: _city.text.trim(),
          country: _country.text.trim(),
        ));
        if (!mounted) return;
        _toast('${_capitalize(_singular)} mis à jour');
        context.go('$_basePath/${widget.id}');
      } else {
        final contact = Contact(
          id: '', // assigné par Supabase
          kind: widget.kind,
          name: _name.text.trim(),
          email: _email.text.trim(),
          phone: _phone.text.trim(),
          company: _company.text.trim(),
          city: _city.text.trim(),
          country: _country.text.trim(),
          totalAmount: 0,
          transactionCount: 0,
          createdAt: DateTime.now(),
        );
        await repo.create(contact);
        if (!mounted) return;
        _toast('${_capitalize(_singular)} créé');
        context.go(_basePath);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur : $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  void _toast(String m) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(m), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sidePadding =
        Breakpoints.isMobile(context) ? AppSpacing.s16 : AppSpacing.s24;
    final existing = _isEditing
        ? ref.watch(contactByIdProvider((kind: widget.kind, id: widget.id!)))
        : null;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        sidePadding,
        AppSpacing.s24,
        sidePadding,
        AppSpacing.s32,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PageHeader(
              title: _isEditing
                  ? 'Modifier le $_singular'
                  : 'Nouveau $_singular',
              breadcrumbs: [
                'Tableau de bord',
                _label,
                _isEditing ? existing?.name ?? 'Inconnu' : 'Nouveau',
              ],
              showBack: true,
              actions: [
                PrimaryButton(
                  label: 'Annuler',
                  onPressed: () => context.go(_basePath),
                  variant: PrimaryButtonVariant.outlined,
                ),
                PrimaryButton(
                  label: _isEditing ? 'Enregistrer' : 'Créer',
                  icon: Icons.check,
                  onPressed: _save,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s24),
            AppCard(
              title: 'Identité',
              child: _TwoCol(
                a: AppTextField(
                  label: 'Nom complet *',
                  hintText: 'Jeanne Dupont',
                  controller: _name,
                  prefixIcon: Icons.person_outline,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Champ requis'
                      : null,
                ),
                b: AppTextField(
                  label: 'Entreprise',
                  hintText: 'Société SARL',
                  controller: _company,
                  prefixIcon: Icons.business_outlined,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s16),
            AppCard(
              title: 'Contact',
              child: _TwoCol(
                a: AppTextField(
                  label: 'E-mail *',
                  hintText: 'vous@exemple.com',
                  controller: _email,
                  prefixIcon: Icons.mail_outline,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) => (v == null || !v.contains('@'))
                      ? 'E-mail invalide'
                      : null,
                ),
                b: AppTextField(
                  label: 'Téléphone',
                  hintText: '+33 1 23 45 67 89',
                  controller: _phone,
                  prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s16),
            AppCard(
              title: 'Localisation',
              child: _TwoCol(
                a: AppTextField(
                  label: 'Ville',
                  hintText: 'Paris',
                  controller: _city,
                  prefixIcon: Icons.location_city_outlined,
                ),
                b: AppTextField(
                  label: 'Pays',
                  hintText: 'France',
                  controller: _country,
                  prefixIcon: Icons.public_outlined,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TwoCol extends StatelessWidget {
  const _TwoCol({required this.a, required this.b});
  final Widget a;
  final Widget b;

  @override
  Widget build(BuildContext context) {
    if (Breakpoints.isMobile(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [a, const SizedBox(height: AppSpacing.s16), b],
      );
    }
    return Row(
      children: [
        Expanded(child: a),
        const SizedBox(width: AppSpacing.s16),
        Expanded(child: b),
      ],
    );
  }
}
