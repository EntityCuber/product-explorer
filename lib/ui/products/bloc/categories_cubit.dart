import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/category.dart';
import '../../../data/repositories/products_repository.dart';

class CategoriesCubit extends Cubit<List<Category>> {
  CategoriesCubit(this._repository) : super(const []);

  final ProductsRepository _repository;

  Future<void> load() async {
    try {
      final categories = await _repository.getCategories();
      if (!isClosed) emit(categories);
    } catch (_) {
      // The list still works without the category chips.
      return;
    }
  }
}
