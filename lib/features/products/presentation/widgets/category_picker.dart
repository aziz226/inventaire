import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/models/taxonomy.dart';

/// Sélecteur hiérarchique de catégorie.
///
/// - Les **catégories racines qui ont des sous-catégories** apparaissent
///   comme en-tête non sélectionnable (en gras, grisées).
/// - Les **sous-catégories** sont indentées et sélectionnables.
/// - Les **catégories racines sans enfant** restent sélectionnables
///   directement.
///
/// Quand une sous-catégorie est choisie, la catégorie parente s'affiche
/// automatiquement sous le champ — l'utilisateur n'a qu'une seule action
/// à faire.
class CategoryPicker extends StatelessWidget {
  const CategoryPicker({
    super.key,
    required this.categories,
    required this.value,
    required this.onChanged,
    this.label = 'Sous-catégorie',
  });

  /// Liste complète (racines + enfants) des catégories.
  final List<Taxonomy> categories;

  /// Id sélectionné (peut être une racine sans enfant OU une sous-catégorie).
  final String? value;

  final ValueChanged<String?> onChanged;
  final String label;

  @override
  Widget build(BuildContext context) {
    // Trie les racines par nom pour un affichage stable.
    final roots = categories.where((c) => c.isRoot).toList()
      ..sort((a, b) =>
          a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    // Construction des items hiérarchiques.
    final items = <DropdownMenuItem<String?>>[
      const DropdownMenuItem<String?>(
        value: null,
        child: Text('—'),
      ),
    ];

    for (final root in roots) {
      final subs = categories.where((c) => c.parentId == root.id).toList()
        ..sort((a, b) =>
            a.name.toLowerCase().compareTo(b.name.toLowerCase()));

      if (subs.isEmpty) {
        // Racine sélectionnable directement (pas de sous-cat).
        items.add(DropdownMenuItem<String?>(
          value: root.id,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.folder_outlined,
                  size: 16, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(root.name),
            ],
          ),
        ));
      } else {
        // En-tête non sélectionnable pour la racine.
        items.add(DropdownMenuItem<String?>(
          value: 'header-${root.id}', // valeur unique, rejetée dans onChanged
          enabled: false,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.folder_open_outlined,
                  size: 16, color: AppColors.textMuted),
              const SizedBox(width: 8),
              Text(
                root.name,
                style: AppTextStyles.label.copyWith(
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ));
        // Sous-catégories, indentées.
        for (final sub in subs) {
          items.add(DropdownMenuItem<String?>(
            value: sub.id,
            child: Padding(
              padding: const EdgeInsets.only(left: AppSpacing.s20),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.subdirectory_arrow_right,
                      size: 14, color: AppColors.info),
                  const SizedBox(width: 6),
                  Text(sub.name),
                ],
              ),
            ),
          ));
        }
      }
    }

    // Résolution du parent (quand une sous-cat est choisie).
    Taxonomy? selected;
    Taxonomy? parent;
    if (value != null) {
      try {
        selected = categories.firstWhere((c) => c.id == value);
      } catch (_) {}
      if (selected?.parentId != null) {
        try {
          parent = categories.firstWhere((c) => c.id == selected!.parentId);
        } catch (_) {}
      }
    }

    // Valeur effectivement passée au Dropdown : null si pas trouvé ou si
    // c'est un header (sinon Flutter crie).
    final safeValue = items.any((it) => it.value == value) ? value : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.label),
        const SizedBox(height: AppSpacing.s8),
        DropdownButtonFormField<String?>(
          initialValue: safeValue,
          decoration: InputDecoration(
            hintText: categories.isEmpty
                ? 'Ajoutez des catégories d\'abord'
                : null,
            prefixIcon: const Icon(Icons.category_outlined, size: 20),
          ),
          icon: const Icon(Icons.keyboard_arrow_down, size: 20),
          style: AppTextStyles.subtitle.copyWith(color: AppColors.textPrimary),
          isExpanded: true,
          items: items,
          onChanged: (v) {
            // Ignore les en-têtes (valeur préfixée "header-").
            if (v != null && v.startsWith('header-')) return;
            onChanged(v);
          },
        ),
        const SizedBox(height: AppSpacing.s8),
        _ParentHelper(parent: parent, selected: selected),
      ],
    );
  }
}

class _ParentHelper extends StatelessWidget {
  const _ParentHelper({this.parent, this.selected});
  final Taxonomy? parent;
  final Taxonomy? selected;

  @override
  Widget build(BuildContext context) {
    if (selected == null) {
      return Text(
        'Choisissez une sous-catégorie pour classer le produit.',
        style: AppTextStyles.caption,
      );
    }
    if (parent == null) {
      // C'est une racine sans parent.
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle_outline,
              size: 14, color: AppColors.success),
          const SizedBox(width: 6),
          Text(
            'Catégorie : ${selected!.name}',
            style: AppTextStyles.caption
                .copyWith(color: AppColors.success),
          ),
        ],
      );
    }
    // C'est une sous-catégorie → on affiche le parent.
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s8,
      ),
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(AppRadius.r8),
      ),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome,
              size: 14, color: AppColors.primary),
          const SizedBox(width: 6),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: AppTextStyles.caption,
                children: [
                  const TextSpan(text: 'Catégorie auto-définie : '),
                  TextSpan(
                    text: parent!.name,
                    style: AppTextStyles.label.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const TextSpan(text: '  →  '),
                  TextSpan(
                    text: selected!.name,
                    style: AppTextStyles.label.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
