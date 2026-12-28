import 'package:material_ui/material_ui.dart';

class AppRefreshIndicator extends StatelessWidget {
  const AppRefreshIndicator({
    super.key,
    required this.onRefresh,
    required this.child,
  });

  final RefreshCallback onRefresh;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      elevation: 1.5,
      strokeWidth: 2,
      backgroundColor: Colors.white,
      child: child,
    );
  }
}
