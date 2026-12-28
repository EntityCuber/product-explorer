import 'package:material_ui/material_ui.dart';

import '../../core/app_theme.dart';
import '../bloc/layout_cubit.dart';
import 'product_card_skeleton.dart';
import 'product_grid_delegate.dart';

class ProductGridSkeleton extends StatelessWidget {
  const ProductGridSkeleton({super.key, required this.layout});

  final ProductsLayout layout;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.md),
      gridDelegate: productGridDelegate(context, layout),
      itemCount: 8,
      itemBuilder: (_, _) => ProductCardSkeleton(layout: layout),
    );
  }
}
