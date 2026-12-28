import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import 'app_shimmer.dart';

String productHeroTag(int id) => 'product-image-$id';

class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.url,
    this.previewUrl = '',
    this.fit = BoxFit.contain,
  });

  final String url;

  /// Shown while [url] loads, or if it fails.
  final String previewUrl;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final fallback = Center(
      child: Icon(Icons.image_not_supported_outlined, color: colors.outline),
    );
    const shimmer = AppShimmer(
      child: ColoredBox(color: Colors.white, child: SizedBox.expand()),
    );
    final preview = previewUrl.isEmpty
        ? null
        : CachedNetworkImage(
            imageUrl: previewUrl,
            fit: fit,
            placeholder: (_, _) => shimmer,
            errorWidget: (_, _, _) => fallback,
          );

    return ColoredBox(
      color: AppColors.tile,
      child: url.isEmpty
          ? preview ?? fallback
          : CachedNetworkImage(
              imageUrl: url,
              fit: fit,
              placeholder: (_, _) => preview ?? shimmer,
              errorWidget: (_, _, _) => preview ?? fallback,
            ),
    );
  }
}
