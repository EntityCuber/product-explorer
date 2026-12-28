import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/product.dart';
import '../../../data/models/products_filter.dart';
import '../../../data/repositories/products_repository.dart';

part 'products_event.dart';
part 'products_state.dart';

/// The product list with its search, category, sort and paging.
class ProductsBloc extends Bloc<ProductsEvent, ProductsState> {
  ProductsBloc(this._repository) : super(const ProductsState()) {
    on<ProductsFirstPageEvent>(_onFirstPage, transformer: restartable());
    on<ProductsSearchChanged>(_onSearchChanged, transformer: restartable());
    on<ProductsNextPageRequested>(_onNextPage, transformer: droppable());
  }

  static const searchDelay = Duration(milliseconds: 400);

  final ProductsRepository _repository;

  /// Lists already loaded, so going back to one is instant.
  final _visited = <ProductsFilter, ProductsState>{};
  ProductsFilter _filter = const ProductsFilter();

  Future<void> _onSearchChanged(
    ProductsSearchChanged event,
    Emitter<ProductsState> emit,
  ) async {
    final category = _filter.category;
    await Future<void>.delayed(searchDelay);
    // Skip if the user kept typing or picked a category meanwhile.
    if (emit.isDone || isClosed || category != _filter.category) return;

    add(_ProductsQueryApplied(event.query.trim()));
  }

  Future<void> _onFirstPage(
    ProductsFirstPageEvent event,
    Emitter<ProductsState> emit,
  ) async {
    switch (event) {
      case ProductsStarted():
        emit(ProductsState(filter: _filter));
        await _loadFirstPage(emit);
      case ProductsRefreshed():
        _visited.clear();
        await _loadFirstPage(emit);
        event._completer.complete();
      case ProductsCategorySelected(:final category):
        await _applyFilter(
          ProductsFilter(category: category, sort: _filter.sort),
          emit,
        );
      case ProductsSortSelected(:final sort):
        await _applyFilter(
          ProductsFilter(
            query: _filter.query,
            category: _filter.category,
            sort: sort,
          ),
          emit,
        );
      case _ProductsQueryApplied(:final query):
        if (query == _filter.query) {
          if (state.status == ProductsStatus.loading) {
            await _loadFirstPage(emit);
          }
          return;
        }
        await _applyFilter(
          ProductsFilter(query: query, sort: _filter.sort),
          emit,
        );
    }
  }

  Future<void> _applyFilter(
    ProductsFilter filter,
    Emitter<ProductsState> emit,
  ) async {
    if (filter == _filter && state.status != ProductsStatus.loading) return;
    if (state.status == ProductsStatus.success && !state.isOffline) {
      _visited[state.filter] = state;
    }
    _filter = filter;

    final visited = _visited[filter];
    if (visited != null) {
      emit(visited);
      return;
    }
    emit(ProductsState(filter: filter));
    await _loadFirstPage(emit);
  }

  Future<void> _loadFirstPage(Emitter<ProductsState> emit) async {
    try {
      final page = await _repository.getProducts(filter: _filter);
      if (emit.isDone) return;

      emit(
        ProductsState(
          status: ProductsStatus.success,
          filter: _filter,
          products: page.products,
          total: page.total,
          isOffline: page.fromCache,
        ),
      );
    } catch (_) {
      if (emit.isDone) return;

      emit(
        state.status == ProductsStatus.success
            ? state.copyWith(isOffline: true)
            : ProductsState(status: ProductsStatus.failure, filter: _filter),
      );
    }
  }

  Future<void> _onNextPage(
    ProductsNextPageRequested event,
    Emitter<ProductsState> emit,
  ) async {
    if (state.status != ProductsStatus.success || !state.hasMore) return;

    final products = state.products;
    if (state.loadMoreFailed) emit(state.copyWith(loadMoreFailed: false));
    // The list may change while the next page is loading.
    bool isStale() => emit.isDone || !identical(state.products, products);

    try {
      final page = await _repository.getProducts(
        skip: products.length,
        filter: state.filter,
      );
      if (isStale()) return;

      emit(
        state.copyWith(
          products: [...products, ...page.products],
          total: page.products.isEmpty ? products.length : page.total,
          isOffline: page.fromCache,
        ),
      );
    } catch (_) {
      if (isStale()) return;
      emit(state.copyWith(loadMoreFailed: true));
    }
  }
}
