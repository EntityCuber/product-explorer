import 'package:material_ui/material_ui.dart';

import '../../../data/models/product.dart';
import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../core/widgets/product_image.dart';
import '../../core/widgets/rating_label.dart';
import '../bloc/layout_cubit.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.layout,
    required this.onTap,
  });

  final Product product;
  final ProductsLayout layout;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final image = ClipRRect(
      borderRadius: BorderRadius.circular(AppSpacing.md),
      child: Hero(
        tag: productHeroTag(product.id),
        child: ProductImage(url: product.thumbnail),
      ),
    );

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.md),
      child: switch (layout) {
        ProductsLayout.grid => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: image),
            const SizedBox(height: AppSpacing.sm),
            _ProductInfo(product: product, titleLines: 1),
          ],
        ),
        ProductsLayout.list => Row(
          children: [
            AspectRatio(aspectRatio: 1, child: image),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: _ProductInfo(product: product, titleLines: 2)),
          ],
        ),
      },
    );
  }
}

class _ProductInfo extends StatelessWidget {
  const _ProductInfo({required this.product, required this.titleLines});

  final Product product;
  final int titleLines;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          product.title,
          maxLines: titleLines,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleSmall,
        ),
        Text(
          formatLabel(product.category),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.outline,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            Expanded(
              child: Text(
                formatPrice(product.price),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            RatingLabel(rating: product.rating),
          ],
        ),
      ],
    );
  }
}
