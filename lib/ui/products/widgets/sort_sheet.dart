import 'package:material_ui/material_ui.dart';

import '../../../data/models/products_filter.dart';
import '../../core/app_theme.dart';

Future<ProductSort?> showSortSheet(BuildContext context, ProductSort selected) {
  return showModalBottomSheet<ProductSort>(
    context: context,
    backgroundColor: Colors.white,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => _SortSheet(selected: selected),
  );
}

class _SortSheet extends StatelessWidget {
  const _SortSheet({required this.selected});

  final ProductSort selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Sort by', style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            for (final sort in ProductSort.values)
              ListTile(
                title: Text(sort == ProductSort.none ? 'Default' : sort.label),
                selected: sort == selected,
                selectedTileColor: AppColors.tile,
                trailing: sort == selected ? const Icon(Icons.check) : null,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                onTap: () => Navigator.of(context).pop(sort),
              ),
          ],
        ),
      ),
    );
  }
}
