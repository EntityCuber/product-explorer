import 'package:material_ui/material_ui.dart';

import '../../../data/models/category.dart';
import '../../../data/models/products_filter.dart';
import '../../core/app_theme.dart';
import '../bloc/layout_cubit.dart';
import 'sort_sheet.dart';

class ProductFilterBar extends StatelessWidget {
  const ProductFilterBar({
    super.key,
    required this.categories,
    required this.filter,
    required this.onCategorySelected,
    required this.onSortSelected,
    required this.layout,
    required this.onToggleLayout,
  });

  final List<Category> categories;
  final ProductsFilter filter;
  final ValueChanged<String> onCategorySelected;
  final ValueChanged<ProductSort> onSortSelected;
  final ProductsLayout layout;
  final VoidCallback onToggleLayout;

  @override
  Widget build(BuildContext context) {
    final chips = SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(left: AppSpacing.md),
      child: Row(
        spacing: AppSpacing.sm,
        children: [
          ActionChip(
            tooltip: 'Sort products',
            avatar: const Icon(Icons.swap_vert, size: 18),
            label: Text(filter.sort.label),
            onPressed: () async {
              final sort = await showSortSheet(context, filter.sort);
              if (sort != null) onSortSelected(sort);
            },
          ),
          for (final (slug, name) in [
            ('', 'All'),
            for (final category in categories) (category.slug, category.name),
          ])
            ChoiceChip(
              label: Text(name),
              selected: filter.query.isEmpty && filter.category == slug,
              showCheckmark: false,
              onSelected: (_) => onCategorySelected(slug),
            ),
        ],
      ),
    );

    return Row(
      children: [
        Expanded(child: chips),
        IconButton(
          tooltip: layout == ProductsLayout.grid ? 'List view' : 'Grid view',
          icon: Icon(
            layout == ProductsLayout.grid
                ? Icons.grid_view_rounded
                : Icons.view_list_rounded,
          ),
          onPressed: onToggleLayout,
        ),
      ],
    );
  }
}
