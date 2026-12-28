import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../router.dart';
import '../../core/app_theme.dart';
import '../../core/widgets/app_refresh_indicator.dart';
import '../../core/widgets/offline_banner.dart';
import '../../core/widgets/status_view.dart';
import '../bloc/categories_cubit.dart';
import '../bloc/layout_cubit.dart';
import '../bloc/products_bloc.dart';
import '../widgets/product_card.dart';
import '../widgets/product_card_skeleton.dart';
import '../widgets/product_filter_bar.dart';
import '../widgets/product_grid_delegate.dart';
import '../widgets/product_grid_skeleton.dart';
import '../widgets/product_search_field.dart';

class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ProductsBloc>();
    final layout = context.watch<LayoutCubit>().state;

    return Scaffold(
      appBar: AppBar(
        scrolledUnderElevation: 0,
        title: Text(
          'Products',
          style: Theme.of(context).textTheme.headlineMedium
              ?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.5),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            BlocBuilder<ProductsBloc, ProductsState>(
              buildWhen: (previous, current) =>
                  previous.filter != current.filter,
              builder: (context, state) => Column(
                children: [
                  ProductSearchField(
                    onChanged: (query) =>
                        bloc.add(ProductsSearchChanged(query)),
                    category: state.filter.category,
                  ),
                  ProductFilterBar(
                    categories: context.watch<CategoriesCubit>().state,
                    filter: state.filter,
                    onCategorySelected: (category) =>
                        bloc.add(ProductsCategorySelected(category)),
                    onSortSelected: (sort) =>
                        bloc.add(ProductsSortSelected(sort)),
                    layout: layout,
                    onToggleLayout: context.read<LayoutCubit>().toggle,
                  ),
                ],
              ),
            ),
            Expanded(
              child: BlocConsumer<ProductsBloc, ProductsState>(
                listener: (context, state) {
                  final categories = context.read<CategoriesCubit>();
                  if (state.status == ProductsStatus.success &&
                      categories.state.isEmpty) {
                    categories.load();
                  }
                },
                builder: (context, state) => switch (state.status) {
                  ProductsStatus.loading => ProductGridSkeleton(layout: layout),
                  ProductsStatus.failure => StatusView(
                    icon: Icons.wifi_off_rounded,
                    title: 'Could not load products',
                    message: 'Check your connection and try again.',
                    onRetry: () => bloc.add(ProductsStarted()),
                    onRefresh: () => _refresh(bloc),
                  ),
                  ProductsStatus.success when state.products.isEmpty =>
                    StatusView(
                      icon: Icons.inventory_2_outlined,
                      title: 'No products',
                      message: state.filter.query.isEmpty
                          ? 'There is nothing to show right now.'
                          : 'Nothing matches "${state.filter.query}".',
                      onRetry: () => bloc.add(ProductsStarted()),
                      onRefresh: () => _refresh(bloc),
                    ),
                  ProductsStatus.success => Column(
                    children: [
                      if (state.isOffline)
                        OfflineBanner(onRetry: () => _refresh(bloc)),
                      Expanded(
                        child: _ProductGrid(
                          key: ValueKey(state.filter),
                          state: state,
                          layout: layout,
                        ),
                      ),
                    ],
                  ),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _refresh(ProductsBloc bloc) {
  final event = ProductsRefreshed();
  bloc.add(event);
  return event.done;
}

class _ProductGrid extends StatelessWidget {
  const _ProductGrid({super.key, required this.state, required this.layout});

  final ProductsState state;
  final ProductsLayout layout;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ProductsBloc>();
    final placeholders = state.hasMore && !state.loadMoreFailed ? 4 : 0;

    return AppRefreshIndicator(
      onRefresh: () => _refresh(bloc),
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification.metrics.extentAfter < 600 && !state.loadMoreFailed) {
            bloc.add(ProductsNextPageRequested());
          }
          return false;
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(AppSpacing.md),
              sliver: SliverGrid.builder(
                gridDelegate: productGridDelegate(context, layout),
                itemCount: state.products.length + placeholders,
                itemBuilder: (context, index) {
                  if (index >= state.products.length) {
                    return ProductCardSkeleton(layout: layout);
                  }

                  final product = state.products[index];

                  return ProductCard(
                    key: ValueKey(product.id),
                    product: product,
                    layout: layout,
                    onTap: () => context.push(
                      Routes.productDetails(product.id),
                      extra: product,
                    ),
                  );
                },
              ),
            ),
            if (state.loadMoreFailed)
              SliverToBoxAdapter(
                child: _RetryFooter(
                  onRetry: () => bloc.add(ProductsNextPageRequested()),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _RetryFooter extends StatelessWidget {
  const _RetryFooter({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Center(
        child: TextButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          label: const Text('Could not load more. Retry'),
        ),
      ),
    );
  }
}
