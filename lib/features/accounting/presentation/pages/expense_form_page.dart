import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/models/expense.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../../../../shared/widgets/inputs/app_text_field.dart';
import '../../../../shared/widgets/page_header.dart';
import '../providers/accounting_providers.dart';

const _paymentMethods = ['Espèces', 'Carte', 'Virement', 'Chèque', 'Mobile Money'];

class ExpenseFormPage extends ConsumerStatefulWidget {
  const ExpenseFormPage({super.key, this.expenseId});

  final String? expenseId;

  @override
  ConsumerState<ExpenseFormPage> createState() => _ExpenseFormPageState();
}

class _ExpenseFormPageState extends ConsumerState<ExpenseFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _description;
  late final TextEditingController _amount;
  late final TextEditingController _notes;
  String _category = ExpenseCategories.values.first;
  String _paymentMethod = _paymentMethods.first;
  DateTime _date = DateTime.now();
  bool _submitting = false;
  bool _initialized = false;

  bool get _isEditing => widget.expenseId != null;

  @override
  void initState() {
    super.initState();
    _description = TextEditingController();
    _amount = TextEditingController();
    _notes = TextEditingController();
  }

  void _ensureInitialized() {
    if (_initialized) return;
    _initialized = true;
    if (_isEditing) {
      final existing = ref.read(expenseByIdProvider(widget.expenseId!));
      if (existing != null) {
        _description.text = existing.description;
        _amount.text = existing.amount.toStringAsFixed(2);
        _notes.text = existing.notes;
        _category = existing.category;
        _paymentMethod = existing.paymentMethod;
        _date = existing.date;
      }
    }
  }

  @override
  void dispose() {
    _description.dispose();
    _amount.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _submitting = true);
    try {
      final repo = ref.read(expensesRepositoryProvider);
      final amount = double.parse(_amount.text.replaceAll(',', '.'));

      if (_isEditing) {
        final existing = ref.read(expenseByIdProvider(widget.expenseId!))!;
        await repo.update(existing.copyWith(
          category: _category,
          description: _description.text.trim(),
          amount: amount,
          date: _date,
          paymentMethod: _paymentMethod,
          notes: _notes.text.trim(),
        ));
        if (!mounted) return;
        _toast('Dépense mise à jour');
      } else {
        await repo.create(Expense(
          id: '',
          category: _category,
          description: _description.text.trim(),
          amount: amount,
          date: _date,
          paymentMethod: _paymentMethod,
          notes: _notes.text.trim(),
          createdAt: DateTime.now(),
        ));
        if (!mounted) return;
        _toast('Dépense enregistrée');
      }
      context.go('/accounting/expenses');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur : $e'),
          backgroundColor: AppColors.danger,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _toast(String m) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(m), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    _ensureInitialized();
    final sidePadding =
        Breakpoints.isMobile(context) ? AppSpacing.s16 : AppSpacing.s24;
    final existing = _isEditing
        ? ref.watch(expenseByIdProvider(widget.expenseId!))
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
              title: _isEditing ? 'Modifier la dépense' : 'Nouvelle dépense',
              breadcrumbs: [
                'Tableau de bord',
                'Comptabilité',
                'Dépenses',
                _isEditing ? (existing?.description ?? 'Inconnue') : 'Nouvelle',
              ],
              showBack: true,
              actions: [
                PrimaryButton(
                  label: 'Annuler',
                  onPressed: () => context.go('/accounting/expenses'),
                  variant: PrimaryButtonVariant.outlined,
                ),
                PrimaryButton(
                  label: _isEditing ? 'Enregistrer' : 'Créer',
                  icon: Icons.check,
                  loading: _submitting,
                  onPressed: _save,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s24),
            AppCard(
              title: 'Informations',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppTextField(
                    label: 'Description *',
                    hintText: 'Loyer du magasin, mars 2026',
                    controller: _description,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Champ requis'
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  _TwoCol(
                    a: _DropdownField(
                      label: 'Catégorie *',
                      value: _category,
                      items: ExpenseCategories.values,
                      onChanged: (v) =>
                          setState(() => _category = v ?? _category),
                    ),
                    b: _DropdownField(
                      label: 'Mode de paiement',
                      value: _paymentMethod,
                      items: _paymentMethods,
                      onChanged: (v) => setState(
                          () => _paymentMethod = v ?? _paymentMethod),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s16),
            AppCard(
              title: 'Montant & date',
              child: _TwoCol(
                a: AppTextField(
                  label: 'Montant *',
                  hintText: '2500,00',
                  controller: _amount,
                  keyboardType: TextInputType.number,
                  prefixIcon: Icons.euro,
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Champ requis';
                    final n = double.tryParse(v.replaceAll(',', '.'));
                    return (n == null || n < 0)
                        ? 'Montant invalide'
                        : null;
                  },
                ),
                b: _DateField(
                  label: 'Date *',
                  value: _date,
                  onTap: _pickDate,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s16),
            AppCard(
              title: 'Notes',
              child: AppTextField(
                controller: _notes,
                hintText: 'Commentaire (optionnel)…',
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

class _DropdownField extends StatelessWidget {
  const _DropdownField({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });
  final String label;
  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.label),
        const SizedBox(height: AppSpacing.s8),
        DropdownButtonFormField<String>(
          initialValue: items.contains(value) ? value : items.first,
          decoration: const InputDecoration(),
          icon: const Icon(Icons.keyboard_arrow_down, size: 20),
          style: AppTextStyles.subtitle
              .copyWith(color: AppColors.textPrimary),
          items: [
            for (final it in items)
              DropdownMenuItem(value: it, child: Text(it)),
          ],
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.onTap,
  });
  final String label;
  final DateTime value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.label),
        const SizedBox(height: AppSpacing.s8),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.r8),
          child: InputDecorator(
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.calendar_today_outlined, size: 20),
            ),
            child: Text(
              AppFormatters.shortDate(value),
              style: AppTextStyles.subtitle,
            ),
          ),
        ),
      ],
    );
  }
}
