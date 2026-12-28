import 'package:material_ui/material_ui.dart';

import '../../core/app_theme.dart';

class ProductSearchField extends StatefulWidget {
  const ProductSearchField({
    super.key,
    required this.onChanged,
    required this.category,
  });

  final ValueChanged<String> onChanged;
  final String category;

  @override
  State<ProductSearchField> createState() => _ProductSearchFieldState();
}

class _ProductSearchFieldState extends State<ProductSearchField> {
  final _controller = TextEditingController();

  @override
  void didUpdateWidget(ProductSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.category != oldWidget.category && widget.category.isNotEmpty) {
      _controller.clear();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onChanged('');
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: TextField(
        controller: _controller,
        onChanged: widget.onChanged,
        onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
        textInputAction: TextInputAction.search,
        maxLength: 40,
        decoration: InputDecoration(
          hintText: 'Search products',
          counterText: '',
          isDense: true,
          filled: true,
          fillColor: AppColors.tile,
          prefixIcon: const Icon(Icons.search),
          suffixIcon: ValueListenableBuilder(
            valueListenable: _controller,
            builder: (_, value, _) => value.text.isEmpty
                ? const SizedBox.shrink()
                : IconButton(
                    tooltip: 'Clear search',
                    icon: const Icon(Icons.close),
                    onPressed: _clear,
                  ),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSpacing.md),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}
