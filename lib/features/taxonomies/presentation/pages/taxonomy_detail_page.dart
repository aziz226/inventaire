import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/models/taxonomy.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/page_header.dart';
import '../providers/taxonomies_providers.dart';

class TaxonomyDetailPage extends ConsumerWidget {
  const TaxonomyDetailPage({
    super.key,
    required this.kind,
    required this.id,
  });

  final TaxonomyKind kind;
  final String id;

  bool get _isCategory => kind == TaxonomyKind.category;
  String get _title => _isCategory ? 'Catégories' : 'Marques';
  String get _basePath => _isCategory ? '/categories' : '/brands';
  IconData get _icon =>
      _isCategory ? Icons.category_outlined : Icons.verified_outlined;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(taxonomyByIdProvider((kind: kind, id: id)));
    final sidePadding =
        Breakpoints.isMobile(context) ? AppSpacing.s16 : AppSpacing.s24;

    if (t == null) {
      return Padding(
        padding: EdgeInsets.all(sidePadding),
        child: EmptyState(
          icon: _icon,
          title: _isCategory
              ? 'Catégorie introuvable'
              : 'Marque introuvable',
          action: PrimaryButton(
            label: 'Retour',
            onPressed: () => context.go(_basePath),
          ),
        ),
      );
    }

    final parent = t.parentId != null
        ? ref.watch(taxonomyByIdProvider((kind: kind, id: t.parentId!)))
        : null;

    final breadcrumbs = <String>[
      'Tableau de bord',
      _title,
      if (parent != null) parent.name,
      t.name,
    ];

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
            title: t.name,
            subtitle: t.isSubCategory
                ? 'Sous-catégorie de ${parent?.name ?? "—"}'
                : (_isCategory ? 'Catégorie' : 'Marque'),
            breadcrumbs: breadcrumbs,
            showBack: true,
            actions: [
              PrimaryButton(
                label: 'Modifier',
                icon: Icons.edit_outlined,
                onPressed: () => context.go('$_basePath/${t.id}/edit'),
                variant: PrimaryButtonVariant.outlined,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s24),
          _MainCard(taxonomy: t, icon: _icon),
          // Section sous-catégories (catégories racines uniquement).
          if (_isCategory && t.isRoot) ...[
            const SizedBox(height: AppSpacing.s24),
            _SubCategoriesCard(parent: t),
          ],
        ],
      ),
    );
  }
}

class _MainCard extends StatelessWidget {
  const _MainCard({required this.taxonomy, required this.icon});
  final Taxonomy taxonomy;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.primarySurface,
                  borderRadius: BorderRadius.circular(AppRadius.r12),
                ),
                child: Icon(icon, size: 28, color: AppColors.primary),
              ),
              const SizedBox(width: AppSpacing.s16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(taxonomy.name, style: AppTextStyles.h3),
                    const SizedBox(height: AppSpacing.s4),
                    Text(
                      '${AppFormatters.number(taxonomy.productCount)} produit${taxonomy.productCount > 1 ? "s" : ""} · créée le ${AppFormatters.shortDate(taxonomy.createdAt)}',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s24),
          const Divider(),
          const SizedBox(height: AppSpacing.s16),
          Text('Description', style: AppTextStyles.subtitle),
          const SizedBox(height: AppSpacing.s8),
          Text(
            taxonomy.description.isEmpty
                ? 'Aucune description.'
                : taxonomy.description,
            style: AppTextStyles.body,
          ),
        ],
      ),
    );
  }
}

class _SubCategoriesCard extends ConsumerWidget {
  const _SubCategoriesCard({required this.parent});
  final Taxonomy parent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subs = ref.watch(subTaxonomiesProvider(
        (kind: TaxonomyKind.category, parentId: parent.id)));

    return AppCard(
      title: 'Sous-catégories',
      trailing: PrimaryButton(
        label: 'Ajouter',
        icon: Icons.add,
        onPressed: () => context.go('/categories/new?parent=${parent.id}'),
      ),
      child: subs.isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s16),
              child: Row(
                children: [
                  const Icon(Icons.info_outline,
                      size: 18, color: AppColors.textMuted),
                  const SizedBox(width: AppSpacing.s8),
                  Expanded(
                    child: Text(
                      'Aucune sous-catégorie pour l\'instant. Ajoutez-en une pour affiner votre classification.',
                      style: AppTextStyles.body,
                    ),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                for (final s in subs) _SubTile(sub: s),
              ],
            ),
    );
  }
}

class _SubTile extends ConsumerWidget {
  const _SubTile({required this.sub});
  final Taxonomy sub;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
      child: InkWell(
        onTap: () => context.go('/categories/${sub.id}'),
        borderRadius: BorderRadius.circular(AppRadius.r8),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s8,
            vertical: AppSpacing.s8,
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.infoSurface,
                  borderRadius: BorderRadius.circular(AppRadius.r8),
                ),
                child: const Icon(Icons.subdirectory_arrow_right,
                    size: 18, color: AppColors.info),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(sub.name, style: AppTextStyles.subtitle),
                    if (sub.description.isNotEmpty)
                      Text(
                        sub.description,
                        style: AppTextStyles.caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.s16),
              Text(
                '${AppFormatters.number(sub.productCount)} produit${sub.productCount > 1 ? "s" : ""}',
                style: AppTextStyles.caption,
              ),
              const SizedBox(width: AppSpacing.s8),
              IconButton(
                icon: const Icon(Icons.edit_outlined, size: 16),
                tooltip: 'Modifier',
                onPressed: () => context.go('/categories/${sub.id}/edit'),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline,
                    size: 16, color: AppColors.danger),
                tooltip: 'Supprimer',
                onPressed: () => _confirmDelete(context, ref),
              ),
              const Icon(Icons.chevron_right,
                  size: 20, color: AppColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer cette sous-catégorie ?'),
        content: Text('Supprimer « ${sub.name} » ? Action irréversible.'),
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
        await ref
            .read(taxonomiesRepositoryProvider)
            .delete(TaxonomyKind.category, sub.id);
      } catch (e) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Échec de la suppression : $e'),
            backgroundColor: AppColors.danger,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}
