String formatPrice(double price) => '\$${price.toStringAsFixed(2)}';

String formatDiscount(double percentage) => '${percentage.round()}% off';

String formatLabel(String slug) {
  return slug
      .split('-')
      .where((word) => word.isNotEmpty)
      .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
      .join(' ');
}

String formatDate(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}
