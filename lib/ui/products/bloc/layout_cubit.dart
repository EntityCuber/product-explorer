import 'package:flutter_bloc/flutter_bloc.dart';

enum ProductsLayout { grid, list }

class LayoutCubit extends Cubit<ProductsLayout> {
  LayoutCubit() : super(ProductsLayout.grid);

  void toggle() => emit(
    state == ProductsLayout.grid ? ProductsLayout.list : ProductsLayout.grid,
  );
}
