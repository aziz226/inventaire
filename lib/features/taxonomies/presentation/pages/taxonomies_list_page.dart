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
import '../../../../shared/widgets/tables/app_data_table.dart';
import '../providers/taxonomies_providers.dart';

class TaxonomiesListPage extends ConsumerWidget {
  const TaxonomiesListPage({super.key, required this.kind});

  final TaxonomyKind kind;

  bool get _isCategory => kind == TaxonomyKind.category;
  String get _title => _isCategory ? 'Catégories' : 'Marques';
  String get _singular => _isCategory ? 'catégorie' : 'marque';
  String get _basePath => _isCategory ? '/categories' : '/brands';
  IconData get _icon =>
      _isCategory ? Icons.category_outlined : Icons.verified_outlined;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roots = ref.watch(rootTaxonomiesProvider(kind));
    final totalRoots =
        ref.watch(taxonomiesProvider(kind)).where((t) => t.isRoot).length;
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
            title: _title,
            subtitle: _isCategory
                ? 'Organisez vos produits par catégorie et sous-catégorie.'
                : 'Suivez les marques de vos produits.',
            breadcrumbs: ['Tableau de bord', _title],
            actions: [
              PrimaryButton(
                label: 'Exporter',
                icon: Icons.file_download_outlined,
                onPressed: () {},
                variant: PrimaryButtonVariant.outlined,
              ),
              PrimaryButton(
                label: 'Ajouter une $_singular',
                icon: Icons.add,
                onPressed: () => context.go('$_basePath/new'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s24),
          TextField(
            onChanged: (v) =>
                ref.read(taxonomiesQueryProvider(kind).notifier).state = v,
            decoration: InputDecoration(
              hintText: 'Rechercher une $_singular…',
              prefixIcon: const Icon(Icons.search, size: 20),
              fillColor: AppColors.surface,
              filled: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s12,
                vertical: AppSpacing.s12,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
          if (roots.isEmpty)
            AppCard(
              child: EmptyState(
                icon: _icon,
                title: totalRoots == 0
                    ? "Aucune $_singular pour l'instant"
                    : 'Aucun résultat',
                subtitle: totalRoots == 0
                    ? 'Ajoutez-en une pour mieux organiser votre catalogue.'
                    : 'Essayez une autre recherche.',
                action: totalRoots == 0
                    ? PrimaryButton(
                        label: 'Ajouter une $_singular',
                        icon: Icons.add,
                        onPressed: () => context.go('$_basePath/new'),
                      )
                    : null,
              ),
            )
          else
            AppCard(
              padding: EdgeInsets.zero,
              child: AppDataTable(
                columns: _isCategory
                    ? const [
                        'Nom',
                        'Description',
                        'Sous-catégories',
                        'Produits',
                        'Créée le',
                        'Actions',
                      ]
                    : const [
                        'Nom',
                        'Description',
                        'Produits',
                        'Créée le',
                        'Actions',
                      ],
                rows: [
                  for (final t in roots) _row(context, ref, t),
                ],
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _row(BuildContext context, WidgetRef ref, Taxonomy t) {
    final subCount = _isCategory
        ? ref.watch(subCountProvider((kind: kind, parentId: t.id)))
        : 0;

    final common = <Widget>[
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              borderRadius: BorderRadius.circular(AppRadius.r8),
            ),
            child: Icon(_icon, size: 18, color: AppColors.primary),
          ),
          const SizedBox(width: AppSpacing.s12),
          Text(t.name, style: AppTextStyles.subtitle),
        ],
      ),
      SizedBox(
        width: 280,
        child: Text(
          t.description,
          style: AppTextStyles.body,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ];

    final middle = _isCategory
        ? <Widget>[
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s8,
                    vertical: AppSpacing.s4,
                  ),
                  decoration: BoxDecoration(
                    color: subCount > 0
                        ? AppColors.infoSurface
                        : AppColors.divider,
                    borderRadius: BorderRadius.circular(AppRadius.r6),
                  ),
                  child: Text(
                    '$subCount',
                    style: AppTextStyles.label.copyWith(
                      color: subCount > 0
                          ? AppColors.info
                          : AppColors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ]
        : <Widget>[];

    final tail = <Widget>[
      Text(AppFormatters.number(t.productCount)),
      Text(AppFormatters.shortDate(t.createdAt)),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.visibility_outlined, size: 18),
            tooltip: 'Voir',
            onPressed: () => context.go('$_basePath/${t.id}'),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined, size: 18),
            tooltip: 'Modifier',
            onPressed: () => context.go('$_basePath/${t.id}/edit'),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline,
                size: 18, color: AppColors.danger),
            tooltip: 'Supprimer',
            onPressed: () => _confirmDelete(context, ref, t, subCount),
          ),
        ],
      ),
    ];

    return [...common, ...middle, ...tail];
  }

  Future<void> _confirmDelete(
      BuildContext context, WidgetRef ref, Taxonomy t, int subCount) async {
    final hasSubs = subCount > 0;
    final message = hasSubs
        ? 'Supprimer « ${t.name} » ? Ses $subCount sous-catégories seront aussi supprimées. Action irréversible.'
        : 'Supprimer « ${t.name} » ? Action irréversible.';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Supprimer cette $_singular ?'),
        content: Text(message),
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
        await ref.read(taxonomiesRepositoryProvider).delete(kind, t.id);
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
