import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:product_explorer/app.dart';
import 'package:product_explorer/data/repositories/products_repository.dart';
import 'package:product_explorer/locator.dart';
import 'package:product_explorer/ui/products/bloc/products_bloc.dart';
import 'package:product_explorer/ui/products/widgets/product_grid_skeleton.dart';

import '../helpers.dart';

Widget buildApp(ProductsRepository repository) {
  locator.registerSingleton<ProductsRepository>(repository);
  return const App();
}

Future<void> waitForSearch(WidgetTester tester) async {
  // Let the bloc receive the event before moving the clock.
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  await tester.pump();
  await tester.pump(ProductsBloc.searchDelay);
  await tester.pumpAndSettle();
}

void main() {
  tearDown(locator.reset);

  testWidgets('shows a loading skeleton then the products', (tester) async {
    final response = Completer<ResponseBody>();
    await tester.pumpWidget(buildApp(buildRepository((_) => response.future)));
    await tester.pump();
    expect(find.byType(ProductGridSkeleton), findsOneWidget);

    response.complete(pageResponse([1]));
    await tester.pumpAndSettle();

    expect(find.text('Product 1'), findsOneWidget);
    expect(find.text('Home Decoration'), findsOneWidget);
    expect(find.text('\$10.00'), findsOneWidget);
    expect(find.text('4.3'), findsOneWidget);
  });

  testWidgets('shows the empty state', (tester) async {
    await tester.pumpWidget(
      buildApp(buildRepository((_) async => pageResponse([]))),
    );
    await tester.pumpAndSettle();

    expect(find.text('No products'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('recovers from an error on retry', (tester) async {
    var attempts = 0;
    await tester.pumpWidget(
      buildApp(
        buildRepository((_) async {
          attempts++;
          return attempts == 1
              ? ResponseBody.fromString('', 500)
              : pageResponse([1]);
        }),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Could not load products'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Product 1'), findsOneWidget);
  });

  testWidgets('opens product details and navigates back', (tester) async {
    await tester.pumpWidget(
      buildApp(buildRepository((_) async => pageResponse([1]))),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Product 1'));
    await tester.pumpAndSettle();

    expect(find.text('Description 1'), findsOneWidget);
    expect(find.text('13% off'), findsOneWidget);
    expect(find.text('Acme'), findsOneWidget);
    expect(find.text('Sam'), findsOneWidget);
    expect(find.byType(Hero), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Products'), findsOneWidget);
  });

  testWidgets('pull to refresh reloads the products', (tester) async {
    var attempts = 0;
    await tester.pumpWidget(
      buildApp(
        buildRepository((_) async {
          attempts++;
          return pageResponse([attempts]);
        }),
      ),
    );
    await tester.pumpAndSettle();

    await tester.fling(find.text('Product 1'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();

    expect(find.text('Product 2'), findsOneWidget);
  });

  testWidgets('searches after typing stops and clears the search', (
    tester,
  ) async {
    final requests = <Uri>[];
    await tester.pumpWidget(
      buildApp(
        buildRepository((request) async {
          requests.add(request.uri);
          return switch (request.uri.queryParameters['q']) {
            null => pageResponse([1]),
            'phone' => pageResponse([2]),
            _ => pageResponse([]),
          };
        }),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'pho');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.enterText(find.byType(TextField), 'phone');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(requests, hasLength(2));
    expect(requests.last.path, '/products/search');
    expect(find.text('Product 2'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'zzz');
    await waitForSearch(tester);
    expect(find.text('Nothing matches "zzz".'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear search'));
    await waitForSearch(tester);
    expect(find.text('Product 1'), findsOneWidget);
  });

  testWidgets('filters by category and sorts', (tester) async {
    final requests = <Uri>[];
    await tester.pumpWidget(
      buildApp(
        buildRepository((request) async {
          requests.add(request.uri);
          return pageResponse([1]);
        }, categories: ['beauty']),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'abc');
    await tester.tap(find.text('BEAUTY'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(requests.last.path, '/products/category/beauty');
    expect(find.text('abc'), findsNothing);

    await tester.tap(find.text('Sort'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Price: low to high'));
    await tester.pumpAndSettle();

    expect(requests.last.path, '/products/category/beauty');
    expect(requests.last.queryParameters['sortBy'], 'price');
    expect(requests.last.queryParameters['order'], 'asc');
  });
}
