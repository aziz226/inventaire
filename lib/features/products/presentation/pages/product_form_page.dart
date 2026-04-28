import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/models/product.dart';
import '../../../../shared/models/taxonomy.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../../../../shared/widgets/inputs/app_text_field.dart';
import '../../../../shared/widgets/page_header.dart';
import '../../../taxonomies/presentation/providers/taxonomies_providers.dart';
import '../providers/products_providers.dart';
import '../widgets/category_picker.dart';

class ProductFormPage extends ConsumerStatefulWidget {
  const ProductFormPage({super.key, this.productId});

  /// `null` → create mode. Otherwise edit the product with this id.
  final String? productId;

  @override
  ConsumerState<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends ConsumerState<ProductFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _sku;
  late final TextEditingController _price;
  late final TextEditingController _cost;
  late final TextEditingController _stock;
  late final TextEditingController _description;
  String? _categoryId;
  String? _brandId;
  String? _existingImageUrl;
  Uint8List? _pickedImageBytes;
  String? _pickedImageExt;
  bool _submitting = false;
  bool _initialized = false;

  bool get _isEditing => widget.productId != null;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController();
    _sku = TextEditingController();
    _price = TextEditingController();
    _cost = TextEditingController();
    _stock = TextEditingController();
    _description = TextEditingController();
  }

  /// Pré-rempli à la première frame (pour pouvoir lire les providers via ref).
  void _ensureInitialized() {
    if (_initialized) return;
    _initialized = true;
    if (_isEditing) {
      final existing = ref.read(productByIdProvider(widget.productId!));
      if (existing != null) {
        _name.text = existing.name;
        _sku.text = existing.sku;
        _price.text = existing.price.toStringAsFixed(2);
        _cost.text = existing.cost.toStringAsFixed(2);
        _stock.text = existing.stock.toString();
        _description.text = existing.description;
        _categoryId = existing.categoryId;
        _brandId = existing.brandId;
        _existingImageUrl = existing.imageUrl;
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _sku.dispose();
    _price.dispose();
    _cost.dispose();
    _stock.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    setState(() {
      _pickedImageBytes = bytes;
      _pickedImageExt = file.name.split('.').last.toLowerCase();
    });
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _submitting = true);
    try {
      final repo = ref.read(productsRepositoryProvider);
      final price = double.parse(_price.text.replaceAll(',', '.'));
      final cost = double.parse(_cost.text.replaceAll(',', '.'));
      final stock = int.parse(_stock.text);

      if (_isEditing) {
        final existing = ref.read(productByIdProvider(widget.productId!))!;
        var payload = existing.copyWith(
          name: _name.text.trim(),
          sku: _sku.text.trim(),
          categoryId: _categoryId,
          brandId: _brandId,
          price: price,
          cost: cost,
          stock: stock,
          description: _description.text.trim(),
        );
        if (_pickedImageBytes != null) {
          final url = await repo.uploadImage(
            productId: payload.id,
            bytes: _pickedImageBytes!,
            extension: _pickedImageExt ?? 'jpg',
          );
          payload = payload.copyWith(imageUrl: url);
        }
        final updated = await repo.update(payload);
        if (!mounted) return;
        _toast('Produit mis à jour');
        context.go('/products/${updated.id}');
      } else {
        // Upload l'image D'ABORD si présente, puis crée le produit avec
        // l'URL directement — comme ça on évite le double-write et le
        // produit apparaît immédiatement avec son image dans le stream.
        String? imageUrl;
        if (_pickedImageBytes != null) {
          imageUrl = await repo.uploadNewImage(
            bytes: _pickedImageBytes!,
            extension: _pickedImageExt ?? 'jpg',
          );
        }
        final draft = Product(
          id: '', // assigné par Supabase
          name: _name.text.trim(),
          sku: _sku.text.trim(),
          categoryId: _categoryId,
          categoryName: '',
          brandId: _brandId,
          brandName: '',
          price: price,
          cost: cost,
          stock: stock,
          description: _description.text.trim(),
          imageUrl: imageUrl,
          createdAt: DateTime.now(),
        );
        await repo.create(draft);
        if (!mounted) return;
        _toast('Produit créé');
        context.go('/products');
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
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    _ensureInitialized();

    final sidePadding =
        Breakpoints.isMobile(context) ? AppSpacing.s16 : AppSpacing.s24;

    final existing = _isEditing
        ? ref.watch(productByIdProvider(widget.productId!))
        : null;

    if (_isEditing && existing == null) {
      return Center(
        child: Text('Produit introuvable', style: AppTextStyles.h3),
      );
    }

    // Toutes les catégories (racines + sous-catégories) — le CategoryPicker
    // gère lui-même l'affichage hiérarchique.
    final categories = ref.watch(taxonomiesProvider(TaxonomyKind.category));
    final brands = ref.watch(taxonomiesProvider(TaxonomyKind.brand));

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
              title: _isEditing ? 'Modifier le produit' : 'Nouveau produit',
              subtitle: _isEditing
                  ? 'Mettez à jour les informations de votre produit.'
                  : 'Ajoutez un nouveau produit à votre inventaire.',
              breadcrumbs: [
                'Tableau de bord',
                'Produits',
                _isEditing ? existing!.name : 'Nouveau',
              ],
              showBack: true,
              actions: [
                PrimaryButton(
                  label: 'Annuler',
                  onPressed: () => context.go('/products'),
                  variant: PrimaryButtonVariant.outlined,
                ),
                PrimaryButton(
                  label: _isEditing ? 'Enregistrer' : 'Créer le produit',
                  icon: Icons.check,
                  loading: _submitting,
                  onPressed: _save,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s24),
            AppCard(
              title: 'Image',
              child: _ImagePicker(
                existingUrl: _existingImageUrl,
                pickedBytes: _pickedImageBytes,
                onPick: _pickImage,
                onRemove: () => setState(() {
                  _pickedImageBytes = null;
                  _existingImageUrl = null;
                }),
              ),
            ),
            const SizedBox(height: AppSpacing.s16),
            AppCard(
              title: 'Général',
              child: _ResponsiveRow(
                children: [
                  AppTextField(
                    label: 'Nom *',
                    hintText: 'Casque sans fil Pro',
                    controller: _name,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Champ requis'
                        : null,
                  ),
                  AppTextField(
                    label: 'SKU *',
                    hintText: 'CSF-2025',
                    controller: _sku,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Champ requis'
                        : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s16),
            AppCard(
              title: 'Classification',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CategoryPicker(
                    categories: categories,
                    value: _categoryId,
                    onChanged: (v) => setState(() => _categoryId = v),
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  _TaxonomyDropdown(
                    label: 'Marque',
                    value: _brandId,
                    items: brands,
                    emptyHint: brands.isEmpty
                        ? 'Ajoutez des marques d\'abord'
                        : null,
                    onChanged: (v) => setState(() => _brandId = v),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s16),
            AppCard(
              title: 'Prix & stock',
              child: Column(
                children: [
                  _ResponsiveRow(
                    children: [
                      AppTextField(
                        label: 'Prix de vente *',
                        hintText: '149,99',
                        controller: _price,
                        keyboardType: TextInputType.number,
                        prefixIcon: Icons.euro,
                        validator: _validateNumber,
                      ),
                      AppTextField(
                        label: 'Coût *',
                        hintText: '82,50',
                        controller: _cost,
                        keyboardType: TextInputType.number,
                        prefixIcon: Icons.euro,
                        validator: _validateNumber,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  AppTextField(
                    label: 'Quantité en stock *',
                    hintText: '100',
                    controller: _stock,
                    keyboardType: TextInputType.number,
                    prefixIcon: Icons.inventory,
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Champ requis';
                      final n = int.tryParse(v);
                      return (n == null || n < 0) ? 'Nombre invalide' : null;
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s16),
            AppCard(
              title: 'Description',
              child: AppTextField(
                controller: _description,
                hintText: 'Décrivez le produit…',
              ),
            ),
          ],
        ),
      ),
    );
  }

  String? _validateNumber(String? v) {
    if (v == null || v.isEmpty) return 'Champ requis';
    final n = double.tryParse(v.replaceAll(',', '.'));
    return (n == null || n < 0) ? 'Montant invalide' : null;
  }
}

class _ImagePicker extends StatelessWidget {
  const _ImagePicker({
    required this.existingUrl,
    required this.pickedBytes,
    required this.onPick,
    required this.onRemove,
  });

  final String? existingUrl;
  final Uint8List? pickedBytes;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final hasImage = pickedBytes != null ||
        (existingUrl != null && existingUrl!.isNotEmpty);

    return Row(
      children: [
        Container(
          width: 96,
          height: 96,
          clipBehavior: Clip.hardEdge,
          decoration: BoxDecoration(
            color: AppColors.primarySurface,
            borderRadius: BorderRadius.circular(AppRadius.r12),
            border: Border.all(color: AppColors.border),
          ),
          child: pickedBytes != null
              ? Image.memory(pickedBytes!, fit: BoxFit.cover)
              : (existingUrl != null && existingUrl!.isNotEmpty
                  ? Image.network(
                      existingUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const Icon(
                        Icons.inventory_2_outlined,
                        size: 36,
                        color: AppColors.primary,
                      ),
                    )
                  : const Icon(
                      Icons.image_outlined,
                      size: 36,
                      color: AppColors.primary,
                    )),
        ),
        const SizedBox(width: AppSpacing.s16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                hasImage
                    ? 'Remplacer l\'image du produit'
                    : 'Ajouter une image produit',
                style: AppTextStyles.subtitle,
              ),
              const SizedBox(height: AppSpacing.s4),
              Text(
                'JPG, PNG ou WebP. Recommandé : carré, 800 × 800 px minimum.',
                style: AppTextStyles.caption,
              ),
              const SizedBox(height: AppSpacing.s12),
              Wrap(
                spacing: AppSpacing.s8,
                children: [
                  OutlinedButton.icon(
                    onPressed: onPick,
                    icon: const Icon(Icons.upload_outlined, size: 18),
                    label: const Text('Choisir un fichier'),
                  ),
                  if (hasImage)
                    TextButton.icon(
                      onPressed: onRemove,
                      icon: const Icon(Icons.delete_outline,
                          size: 18, color: AppColors.danger),
                      label: const Text(
                        'Retirer',
                        style: TextStyle(color: AppColors.danger),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ResponsiveRow extends StatelessWidget {
  const _ResponsiveRow({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (Breakpoints.isMobile(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.s16),
            children[i],
          ],
        ],
      );
    }
    return Row(
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(width: AppSpacing.s16),
          Expanded(child: children[i]),
        ],
      ],
    );
  }
}

class _TaxonomyDropdown extends StatelessWidget {
  const _TaxonomyDropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.emptyHint,
  });

  final String label;
  final String? value;
  final List<Taxonomy> items;
  final String? emptyHint;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.label),
        const SizedBox(height: AppSpacing.s8),
        DropdownButtonFormField<String?>(
          initialValue: items.any((it) => it.id == value) ? value : null,
          decoration: InputDecoration(
            hintText: emptyHint,
          ),
          icon: const Icon(Icons.keyboard_arrow_down, size: 20),
          style:
              AppTextStyles.subtitle.copyWith(color: AppColors.textPrimary),
          items: [
            const DropdownMenuItem<String?>(
              value: null,
              child: Text('—'),
            ),
            for (final it in items)
              DropdownMenuItem<String?>(
                value: it.id,
                child: Text(it.name),
              ),
          ],
          onChanged: onChanged,
        ),
      ],
    );
  }
}
