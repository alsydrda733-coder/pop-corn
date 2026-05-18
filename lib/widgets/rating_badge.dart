import 'package:flutter/material.dart';

enum RatingBadgeSize { small, medium, large }

/// Star icon + numeric rating displayed in a badge.
class RatingBadge extends StatelessWidget {
  final double rating;
  final RatingBadgeSize size;

  const RatingBadge({
    super.key,
    required this.rating,
    this.size = RatingBadgeSize.medium,
  });

  @override
  Widget build(BuildContext context) {
    final (iconSize, fontSize, padding) = switch (size) {
      RatingBadgeSize.small => (10.0, 10.0, const EdgeInsets.symmetric(horizontal: 5, vertical: 2)),
      RatingBadgeSize.medium => (13.0, 12.0, const EdgeInsets.symmetric(horizontal: 7, vertical: 4)),
      RatingBadgeSize.large => (16.0, 14.0, const EdgeInsets.symmetric(horizontal: 10, vertical: 5)),
    };

    final color = _ratingColor(rating);

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_rounded, color: color, size: iconSize),
          const SizedBox(width: 3),
          Text(
            rating.toStringAsFixed(1),
            style: TextStyle(
              color: Colors.white,
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
            ),
          ),
        ],
      ),
    );
  }

  Color _ratingColor(double rating) {
    if (rating >= 8.0) return const Color(0xFF4CAF50); // green
    if (rating >= 6.5) return const Color(0xFFFFD700); // gold
    if (rating >= 5.0) return const Color(0xFFFF9800); // orange
    return const Color(0xFFE51934);                    // red
  }
}
