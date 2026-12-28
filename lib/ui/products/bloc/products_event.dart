part of 'products_bloc.dart';

sealed class ProductsEvent {}

sealed class ProductsFirstPageEvent extends ProductsEvent {}

final class ProductsStarted extends ProductsFirstPageEvent {}

final class ProductsRefreshed extends ProductsFirstPageEvent {
  final _completer = Completer<void>();

  Future<void> get done => _completer.future;
}

final class ProductsCategorySelected extends ProductsFirstPageEvent {
  ProductsCategorySelected(this.category);

  final String category;
}

final class ProductsSortSelected extends ProductsFirstPageEvent {
  ProductsSortSelected(this.sort);

  final ProductSort sort;
}

final class _ProductsQueryApplied extends ProductsFirstPageEvent {
  _ProductsQueryApplied(this.query);

  final String query;
}

final class ProductsSearchChanged extends ProductsEvent {
  ProductsSearchChanged(this.query);

  final String query;
}

final class ProductsNextPageRequested extends ProductsEvent {}
