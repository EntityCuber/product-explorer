import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'data/models/product.dart';
import 'ui/product_details/screens/product_details_screen.dart';
import 'ui/products/screens/products_screen.dart';

abstract final class Routes {
  static const products = '/products';

  static String productDetails(int id) => '$products/$id';
}

GoRouter createRouter() {
  return GoRouter(
    initialLocation: Routes.products,
    routes: [
      GoRoute(
        path: Routes.products,
        pageBuilder: (_, state) =>
            MaterialPage(key: state.pageKey, child: const ProductsScreen()),
        routes: [
          GoRoute(
            path: ':id',
            // No product to show when not opened from the list.
            redirect: (_, state) =>
                state.extra is Product ? null : Routes.products,
            pageBuilder: (_, state) => MaterialPage(
              key: state.pageKey,
              child: ProductDetailsScreen(product: state.extra! as Product),
            ),
          ),
        ],
      ),
    ],
  );
}
