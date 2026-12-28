import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static const _seed = Color(0xFF2F5D62);

  static ThemeData get light {
    final colors = ColorScheme.fromSeed(seedColor: _seed)
        .copyWith(surface: Colors.white);

    return ThemeData(
      colorScheme: colors,
      scaffoldBackgroundColor: Colors.white,
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      chipTheme: const ChipThemeData(backgroundColor: Colors.white),
    );
  }
}

abstract final class AppColors {
  static const tile = Color(0xFFF5F5F5);
}

abstract final class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
}
