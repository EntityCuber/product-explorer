import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart';

class AppShimmer extends StatelessWidget {
  const AppShimmer({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFFF1F1F1),
      highlightColor: const Color(0xFFFAFAFA),
      period: const Duration(milliseconds: 1600),
      child: child,
    );
  }
}
