import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:product_explorer/ui/products/bloc/products_bloc.dart';

import '../helpers.dart';

void main() {
  Future<ProductsState> send(ProductsBloc bloc, ProductsEvent event) {
    final next = bloc.stream.firstWhere(
      (state) => state.status != ProductsStatus.loading,
    );
    bloc.add(event);
    return next;
  }

  test('loads the first page and appends the next one', () async {
    final bloc = ProductsBloc(
      buildRepository((request) async {
        return request.uri.queryParameters['skip'] == '0'
            ? pageResponse([1, 2], total: 3)
            : pageResponse([3], total: 3);
      }),
    );
    addTearDown(bloc.close);

    final first = await send(bloc, ProductsStarted());
    expect(first.hasMore, isTrue);

    final second = await send(bloc, ProductsNextPageRequested());
    expect(second.products.map((product) => product.id), [1, 2, 3]);
    expect(second.hasMore, isFalse);
  });

  test('keeps loaded products when the next page fails', () async {
    final bloc = ProductsBloc(
      buildRepository((request) async {
        if (request.uri.queryParameters['skip'] != '0') {
          throw const SocketException('offline');
        }
        return pageResponse([1, 2], total: 4);
      }),
    );
    addTearDown(bloc.close);

    await send(bloc, ProductsStarted());
    final state = await send(bloc, ProductsNextPageRequested());

    expect(state.products, hasLength(2));
    expect(state.loadMoreFailed, isTrue);
  });

  test('a newer filter replaces a slower one', () async {
    final bloc = ProductsBloc(
      buildRepository((request) async {
        if (request.uri.path.endsWith('/slow')) {
          await Future<void>.delayed(const Duration(milliseconds: 50));
          return pageResponse([1]);
        }
        return pageResponse([2]);
      }),
    );
    addTearDown(bloc.close);

    bloc
      ..add(ProductsCategorySelected('slow'))
      ..add(ProductsCategorySelected('fast'));
    await Future<void>.delayed(const Duration(milliseconds: 100));

    expect(bloc.state.filter.category, 'fast');
    expect(bloc.state.products.single.id, 2);
  });
}
