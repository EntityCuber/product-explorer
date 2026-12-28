import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'locator.dart';
import 'router.dart';
import 'ui/core/app_theme.dart';
import 'ui/products/bloc/categories_cubit.dart';
import 'ui/products/bloc/layout_cubit.dart';
import 'ui/products/bloc/products_bloc.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  final _router = createRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => ProductsBloc(locator())..add(ProductsStarted()),
        ),
        BlocProvider(create: (_) => LayoutCubit()),
        BlocProvider(create: (_) => CategoriesCubit(locator())..load()),
      ],
      child: MaterialApp.router(
        title: 'Product Explorer',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        routerConfig: _router,
      ),
    );
  }
}
