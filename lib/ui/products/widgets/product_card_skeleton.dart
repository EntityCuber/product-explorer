import 'package:material_ui/material_ui.dart';

import '../../core/app_theme.dart';
import '../../core/widgets/app_shimmer.dart';
import '../bloc/layout_cubit.dart';

class ProductCardSkeleton extends StatelessWidget {
  const ProductCardSkeleton({super.key, required this.layout});

  final ProductsLayout layout;

  @override
  Widget build(BuildContext context) {
    const lines = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _Block(width: 120, height: 14),
        SizedBox(height: AppSpacing.sm),
        _Block(width: 80, height: 12),
        SizedBox(height: AppSpacing.sm),
        _Block(width: 60, height: 16),
      ],
    );

    return AppShimmer(
      child: switch (layout) {
        ProductsLayout.grid => const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _Block(width: double.infinity)),
            SizedBox(height: AppSpacing.sm),
            lines,
          ],
        ),
        ProductsLayout.list => const Row(
          children: [
            AspectRatio(aspectRatio: 1, child: _Block()),
            SizedBox(width: AppSpacing.md),
            lines,
          ],
        ),
      },
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({this.width, this.height});

  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(
          height == null ? AppSpacing.md : AppSpacing.xs,
        ),
      ),
    );
  }
}
