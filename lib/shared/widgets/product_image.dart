import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';

/// Miniature produit avec états loading/error/empty explicites.
///
/// Utilise `Image.network` avec `loadingBuilder` + `errorBuilder` pour
/// éviter les écrans blancs silencieux (courants sur Flutter Web quand la
/// politique Storage n'est pas configurée correctement).
class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    this.imageUrl,
    this.size = 36,
    this.iconSize = 16,
    this.radius = 8,
  });

  final String? imageUrl;
  final double size;
  final double iconSize;
  final double radius;

  bool get _hasUrl => imageUrl != null && imageUrl!.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: _hasUrl
          ? Image.network(
              imageUrl!,
              fit: BoxFit.contain,
              gaplessPlayback: true,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return Center(
                  child: SizedBox(
                    width: iconSize,
                    height: iconSize,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      value: progress.expectedTotalBytes != null
                          ? progress.cumulativeBytesLoaded /
                              progress.expectedTotalBytes!
                          : null,
                      color: AppColors.primary,
                    ),
                  ),
                );
              },
              errorBuilder: (context, error, stack) => Tooltip(
                message:
                    'Impossible de charger l\'image. Vérifiez que le bucket "product-images" est public et que les policies Storage sont configurées.',
                child: Icon(
                  Icons.broken_image_outlined,
                  size: iconSize,
                  color: AppColors.danger,
                ),
              ),
            )
          : Icon(
              Icons.inventory_2_outlined,
              size: iconSize,
              color: AppColors.primary,
            ),
    );
  }
}

/// Grande version pour la page détail (avec URL affichée quand ça échoue,
/// pour aider au debug).
class ProductImageLarge extends StatelessWidget {
  const ProductImageLarge({super.key, this.imageUrl, this.height = 240});

  final String? imageUrl;
  final double height;

  @override
  Widget build(BuildContext context) {
    final hasUrl = imageUrl != null && imageUrl!.isNotEmpty;

    return Container(
      height: height,
      width: double.infinity,
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppRadius.r12),
        border: Border.all(color: AppColors.border),
      ),
      child: hasUrl
          ? Image.network(
              imageUrl!,
              fit: BoxFit.contain,
              gaplessPlayback: true,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return const Center(child: CircularProgressIndicator());
              },
              errorBuilder: (context, error, stack) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.s16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.broken_image_outlined,
                          size: 48, color: AppColors.danger),
                      const SizedBox(height: AppSpacing.s8),
                      Text("Impossible de charger l'image",
                          style: AppTextStyles.subtitle),
                      const SizedBox(height: AppSpacing.s4),
                      Text(
                        'Ré-exécute supabase/schema.sql pour configurer le bucket product-images et ses policies.',
                        style: AppTextStyles.caption,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            )
          : const Center(
              child: Icon(
                Icons.image_outlined,
                size: 48,
                color: AppColors.textMuted,
              ),
            ),
    );
  }
}
