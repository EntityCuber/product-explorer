import 'package:material_ui/material_ui.dart';

import '../../../data/models/product.dart';
import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../core/widgets/rating_label.dart';
import '../widgets/detail_section.dart';
import '../widgets/image_gallery.dart';
import '../widgets/review_tile.dart';

class ProductDetailsScreen extends StatelessWidget {
  const ProductDetailsScreen({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dimensions = product.dimensions;
    final specifications = <String, String?>{
      'Brand': product.brand,
      'Category': formatLabel(product.category),
      'Stock': '${product.stock}',
      'Availability': product.availabilityStatus,
      'SKU': product.sku,
      'Weight': product.weight?.toString(),
      'Dimensions': dimensions == null
          ? null
          : '${dimensions.width} x ${dimensions.height} x ${dimensions.depth}',
      'Minimum order': product.minimumOrderQuantity?.toString(),
      'Warranty': product.warrantyInformation,
      'Shipping': product.shippingInformation,
      'Returns': product.returnPolicy,
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Details')),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ImageGallery(
                productId: product.id,
                images: product.images,
                thumbnail: product.thumbnail,
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(product.title, style: theme.textTheme.headlineSmall),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.md,
                      runSpacing: AppSpacing.sm,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          formatPrice(product.price),
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (product.discountPercentage > 0)
                          Chip(
                            label: Text(
                              formatDiscount(product.discountPercentage),
                            ),
                          ),
                        RatingLabel(rating: product.rating),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(product.description, style: theme.textTheme.bodyLarge),
                    if (product.tags.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.md),
                      Wrap(
                        spacing: AppSpacing.sm,
                        children: [
                          for (final tag in product.tags)
                            Chip(label: Text(formatLabel(tag))),
                        ],
                      ),
                    ],
                    DetailSection(
                      title: 'Specifications',
                      children: [
                        for (final MapEntry(:key, :value)
                            in specifications.entries)
                          if (value != null)
                            DetailRow(label: key, value: value),
                      ],
                    ),
                    if (product.reviews.isNotEmpty)
                      DetailSection(
                        title: 'Reviews',
                        children: [
                          for (final review in product.reviews)
                            ReviewTile(review: review),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
