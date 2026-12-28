import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_theme.dart';
import '../../core/widgets/product_image.dart';
import '../bloc/gallery_cubit.dart';

class ImageGallery extends StatelessWidget {
  const ImageGallery({
    super.key,
    required this.productId,
    required this.images,
    required this.thumbnail,
  });

  final int productId;
  final List<String> images;
  final String thumbnail;

  @override
  Widget build(BuildContext context) {
    final pages = images.isEmpty ? const [''] : images;

    return BlocProvider(
      create: (_) => GalleryCubit(),
      child: Column(
        children: [
          SizedBox(
            height: 300,
            child: Builder(
              builder: (context) => PageView.builder(
                itemCount: pages.length,
                onPageChanged: context.read<GalleryCubit>().showPage,
                itemBuilder: (_, index) {
                  final image = ProductImage(
                    url: pages[index],
                    // The thumbnail only matches the first image.
                    previewUrl: index == 0 ? thumbnail : '',
                  );
                  if (index != 0) return image;

                  return Hero(
                    tag: productHeroTag(productId),
                    flightShuttleBuilder: (_, _, _, _, _) =>
                        ProductImage(url: thumbnail),
                    child: image,
                  );
                },
              ),
            ),
          ),
          if (pages.length > 1) _PageIndicator(count: pages.length),
        ],
      ),
    );
  }
}

class _PageIndicator extends StatelessWidget {
  const _PageIndicator({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: BlocBuilder<GalleryCubit, int>(
        builder: (context, page) => Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var index = 0; index < count; index++)
              Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: index == page ? colors.primary : colors.outlineVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
