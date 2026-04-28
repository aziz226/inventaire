import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/models/taxonomy.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../../../../shared/widgets/inputs/app_text_field.dart';
import '../../../../shared/widgets/page_header.dart';
import '../providers/taxonomies_providers.dart';

class TaxonomyFormPage extends ConsumerStatefulWidget {
  const TaxonomyFormPage({
    super.key,
    required this.kind,
    this.id,
    this.presetParentId,
  });

  final TaxonomyKind kind;
  final String? id;

  /// Pré-sélectionne un parent (utilisé quand on arrive depuis le détail
  /// d'une catégorie via `/categories/new?parent=<id>`).
  final String? presetParentId;

  @override
  ConsumerState<TaxonomyFormPage> createState() => _TaxonomyFormPageState();
}

class _TaxonomyFormPageState extends ConsumerState<TaxonomyFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _description;
  String? _parentId;

  bool get _isEditing => widget.id != null;
  bool get _isCategory => widget.kind == TaxonomyKind.category;
  String get _title => _isCategory ? 'Catégories' : 'Marques';
  String get _singular => _isCategory ? 'catégorie' : 'marque';
  String get _basePath => _isCategory ? '/categories' : '/brands';

  @override
  void initState() {
    super.initState();
    final existing = _isEditing
        ? ref
            .read(taxonomyByIdProvider((kind: widget.kind, id: widget.id!)))
        : null;
    _name = TextEditingController(text: existing?.name ?? '');
    _description =
        TextEditingController(text: existing?.description ?? '');
    _parentId = existing?.parentId ?? widget.presetParentId;
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final repo = ref.read(taxonomiesRepositoryProvider);

    try {
      if (_isEditing) {
        final existing = ref.read(
            taxonomyByIdProvider((kind: widget.kind, id: widget.id!)))!;
        await repo.update(
          widget.kind,
          existing.copyWith(
            name: _name.text.trim(),
            description: _description.text.trim(),
            parentId: _isCategory ? _parentId : null,
            clearParent: _isCategory && _parentId == null,
          ),
        );
        if (!mounted) return;
        _toast('${_capitalize(_singular)} mise à jour');
        context.go('$_basePath/${widget.id}');
      } else {
        final t = Taxonomy(
          id: '', // assigné par Supabase
          kind: widget.kind,
          name: _name.text.trim(),
          description: _description.text.trim(),
          productCount: 0,
          createdAt: DateTime.now(),
          parentId: _isCategory ? _parentId : null,
        );
        await repo.create(widget.kind, t);
        if (!mounted) return;
        _toast(_parentId != null
            ? 'Sous-catégorie créée'
            : '${_capitalize(_singular)} créée');
        if (_parentId != null) {
          context.go('$_basePath/$_parentId');
        } else {
          context.go(_basePath);
        }
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur : $e'),
          backgroundColor: AppColors.danger,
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
        ? ref.watch(taxonomyByIdProvider((kind: widget.kind, id: widget.id!)))
        : null;

    // Candidats parents pour les catégories : racines, sauf l'item lui-même.
    final parentCandidates = _isCategory
        ? ref
            .watch(taxonomiesProvider(widget.kind))
            .where((t) => t.isRoot && t.id != widget.id)
            .toList()
        : <Taxonomy>[];

    final headerTitle = _isEditing
        ? 'Modifier la $_singular'
        : (_parentId != null ? 'Nouvelle sous-catégorie' : 'Nouvelle $_singular');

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
              title: headerTitle,
              breadcrumbs: [
                'Tableau de bord',
                _title,
                _isEditing ? existing?.name ?? 'Inconnue' : 'Nouvelle',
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
              title: 'Informations',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppTextField(
                    label: 'Nom *',
                    hintText: _isCategory ? 'Électronique' : 'AudioMax',
                    controller: _name,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Champ requis'
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  AppTextField(
                    label: 'Description',
                    hintText: 'Courte description…',
                    controller: _description,
                  ),
                ],
              ),
            ),
            if (_isCategory) ...[
              const SizedBox(height: AppSpacing.s16),
              _ParentCard(
                candidates: parentCandidates,
                value: _parentId,
                onChanged: (v) => setState(() => _parentId = v),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ParentCard extends StatelessWidget {
  const _ParentCard({
    required this.candidates,
    required this.value,
    required this.onChanged,
  });

  final List<Taxonomy> candidates;
  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      title: 'Hiérarchie',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Laissez vide pour créer une catégorie racine, ou choisissez une catégorie parente pour créer une sous-catégorie.',
            style: AppTextStyles.caption,
          ),
          const SizedBox(height: AppSpacing.s12),
          Text('Catégorie parente', style: AppTextStyles.label),
          const SizedBox(height: AppSpacing.s8),
          DropdownButtonFormField<String?>(
            initialValue: candidates.any((c) => c.id == value) ? value : null,
            decoration: const InputDecoration(),
            icon: const Icon(Icons.keyboard_arrow_down, size: 20),
            style: AppTextStyles.subtitle
                .copyWith(color: AppColors.textPrimary),
            items: [
              const DropdownMenuItem<String?>(
                value: null,
                child: Text('Aucune (catégorie racine)'),
              ),
              for (final c in candidates)
                DropdownMenuItem<String?>(
                  value: c.id,
                  child: Text(c.name),
                ),
            ],
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
