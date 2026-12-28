import 'package:material_ui/material_ui.dart';

import '../../../data/models/product.dart';
import '../../core/formatters.dart';
import '../../core/widgets/rating_label.dart';

class ReviewTile extends StatelessWidget {
  const ReviewTile({super.key, required this.review});

  final Review review;

  @override
  Widget build(BuildContext context) {
    final date = review.date;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(review.reviewerName),
      subtitle: Text(
        [review.comment, if (date != null) formatDate(date)].join('\n'),
      ),
      trailing: RatingLabel(rating: review.rating.toDouble()),
    );
  }
}
