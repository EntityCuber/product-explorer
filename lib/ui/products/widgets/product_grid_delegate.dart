import 'package:material_ui/material_ui.dart';

import '../../core/app_theme.dart';
import '../bloc/layout_cubit.dart';

SliverGridDelegate productGridDelegate(
  BuildContext context,
  ProductsLayout layout,
) {
  final textScaler = MediaQuery.textScalerOf(context);

  return switch (layout) {
    ProductsLayout.grid => SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: 220,
      mainAxisExtent: 160 + textScaler.scale(110),
      mainAxisSpacing: AppSpacing.md,
      crossAxisSpacing: AppSpacing.md,
    ),
    ProductsLayout.list => SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 1,
      mainAxisExtent: 40 + textScaler.scale(80),
      mainAxisSpacing: AppSpacing.md,
    ),
  };
}
