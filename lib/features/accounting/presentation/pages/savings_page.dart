import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/models/savings_movement.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/inputs/app_text_field.dart';
import '../../../../shared/widgets/page_header.dart';
import '../../../../shared/widgets/tables/app_data_table.dart';
import '../providers/accounting_providers.dart';

class SavingsPage extends ConsumerWidget {
  const SavingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncList = ref.watch(savingsStreamProvider);
    final balance = ref.watch(savingsBalanceProvider);
    final sidePadding =
        Breakpoints.isMobile(context) ? AppSpacing.s16 : AppSpacing.s24;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        sidePadding,
        AppSpacing.s24,
        sidePadding,
        AppSpacing.s32,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageHeader(
            title: 'Coffre d\'épargne',
            subtitle:
                'Mettez de côté une partie de vos bénéfices et suivez l\'évolution.',
            breadcrumbs: const ['Tableau de bord', 'Comptabilité', 'Épargne'],
            actions: [
              PrimaryButton(
                label: 'Déposer',
                icon: Icons.arrow_upward,
                variant: PrimaryButtonVariant.outlined,
                onPressed: () => _openDialog(
                  context,
                  ref,
                  SavingsDirection.deposit,
                ),
              ),
              PrimaryButton(
                label: 'Retirer',
                icon: Icons.arrow_downward,
                onPressed: () => _openDialog(
                  context,
                  ref,
                  SavingsDirection.withdrawal,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s24),
          _BalanceCard(balance: balance),
          const SizedBox(height: AppSpacing.s24),
          AppCard(
            title: 'Historique des mouvements',
            child: asyncList.when(
              loading: () => const SizedBox(
                height: 160,
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => EmptyState(
                icon: Icons.error_outline,
                title: 'Erreur de chargement',
                subtitle: '$e',
              ),
              data: (list) => list.isEmpty
                  ? const EmptyState(
                      icon: Icons.savings_outlined,
                      title: 'Aucun mouvement',
                      subtitle:
                          'Effectuez votre premier dépôt pour commencer à épargner.',
                    )
                  : AppDataTable(
                      columns: const [
                        'Type',
                        'Date',
                        'Montant',
                        'Note',
                        'Actions',
                      ],
                      rows: [
                        for (final m in list) _row(context, ref, m),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _row(
      BuildContext context, WidgetRef ref, SavingsMovement m) {
    final isDeposit = m.direction == SavingsDirection.deposit;
    final color = isDeposit ? AppColors.success : AppColors.danger;
    return [
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: isDeposit
                  ? AppColors.successSurface
                  : AppColors.dangerSurface,
              borderRadius: BorderRadius.circular(AppRadius.r8),
            ),
            child: Icon(
              isDeposit ? Icons.arrow_upward : Icons.arrow_downward,
              size: 18,
              color: color,
            ),
          ),
          const SizedBox(width: AppSpacing.s12),
          Text(m.direction.label, style: AppTextStyles.subtitle),
        ],
      ),
      Text(AppFormatters.shortDate(m.date)),
      Text(
        (isDeposit ? '+ ' : '- ') + AppFormatters.currency(m.amount),
        style: AppTextStyles.subtitle.copyWith(color: color),
      ),
      SizedBox(
        width: 240,
        child: Text(
          m.note.isEmpty ? '—' : m.note,
          style: AppTextStyles.body,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      IconButton(
        icon: const Icon(Icons.delete_outline,
            size: 18, color: AppColors.danger),
        tooltip: 'Supprimer',
        onPressed: () => _confirmDelete(context, ref, m),
      ),
    ];
  }

  Future<void> _confirmDelete(
      BuildContext context, WidgetRef ref, SavingsMovement m) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer ce mouvement ?'),
        content: Text(
            'Supprimer ${m.direction.label.toLowerCase()} de ${AppFormatters.currency(m.amount)} ? Le solde sera recalculé.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style:
                ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      try {
        await ref.read(savingsRepositoryProvider).delete(m.id);
      } catch (e) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur : $e'),
            backgroundColor: AppColors.danger,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _openDialog(
    BuildContext context,
    WidgetRef ref,
    SavingsDirection direction,
  ) async {
    await showDialog(
      context: context,
      builder: (_) => _MovementDialog(direction: direction),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.balance});
  final double balance;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primaryDark],
        ),
        borderRadius: BorderRadius.circular(AppRadius.r12),
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(AppRadius.r12),
            ),
            child: const Icon(Icons.savings_outlined,
                size: 32, color: Colors.white),
          ),
          const SizedBox(width: AppSpacing.s20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Solde du coffre',
                  style: AppTextStyles.body.copyWith(
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
                const SizedBox(height: AppSpacing.s4),
                Text(
                  AppFormatters.currency(balance),
                  style: AppTextStyles.h1.copyWith(color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────
// Dialog de dépôt / retrait
// ──────────────────────────────────────────────────────────────────────

class _MovementDialog extends ConsumerStatefulWidget {
  const _MovementDialog({required this.direction});
  final SavingsDirection direction;

  @override
  ConsumerState<_MovementDialog> createState() => _MovementDialogState();
}

class _MovementDialogState extends ConsumerState<_MovementDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final amount = double.parse(_amount.text.replaceAll(',', '.'));

    // Pour un retrait, vérifier qu'on a les fonds.
    if (widget.direction == SavingsDirection.withdrawal) {
      final balance = ref.read(savingsBalanceProvider);
      if (amount > balance) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Solde insuffisant : ${AppFormatters.currency(balance)} disponibles.'),
            backgroundColor: AppColors.danger,
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }
    }

    setState(() => _submitting = true);
    try {
      await ref.read(savingsRepositoryProvider).create(SavingsMovement(
            id: '',
            direction: widget.direction,
            amount: amount,
            note: _note.text.trim(),
            date: DateTime.now(),
            createdAt: DateTime.now(),
          ));
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${widget.direction.label} enregistré'),
          behavior: SnackBarBehavior.floating,
        ),
      );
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

  @override
  Widget build(BuildContext context) {
    final isDeposit = widget.direction == SavingsDirection.deposit;
    return AlertDialog(
      title: Text(isDeposit ? 'Nouveau dépôt' : 'Nouveau retrait'),
      content: Form(
        key: _formKey,
        child: SizedBox(
          width: 360,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppTextField(
                label: 'Montant *',
                hintText: '1000,00',
                controller: _amount,
                keyboardType: TextInputType.number,
                prefixIcon: Icons.euro,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Champ requis';
                  final n = double.tryParse(v.replaceAll(',', '.'));
                  return (n == null || n <= 0) ? 'Montant invalide' : null;
                },
              ),
              const SizedBox(height: AppSpacing.s16),
              AppTextField(
                label: 'Note',
                hintText: isDeposit
                    ? 'Épargne sur bénéfices de mars'
                    : 'Achat équipement',
                controller: _note,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed:
              _submitting ? null : () => Navigator.of(context).pop(),
          child: const Text('Annuler'),
        ),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor:
                isDeposit ? AppColors.success : AppColors.primary,
          ),
          onPressed: _submitting ? null : _submit,
          icon: _submitting
              ? const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Icon(isDeposit ? Icons.arrow_upward : Icons.arrow_downward,
                  size: 18),
          label: Text(isDeposit ? 'Déposer' : 'Retirer'),
        ),
      ],
    );
  }
}
