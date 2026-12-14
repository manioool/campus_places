import 'package:flutter/material.dart';

/// A reusable rating badge widget displaying a star icon and 1-decimal score.
///
/// Designed to be reused across multiple screens (e.g., compact inside list
/// tiles and standard-sized on the place detail screen).
class RatingPill extends StatelessWidget {
  final double rating;
  final bool compact;

  const RatingPill({
    super.key,
    required this.rating,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final double clampedRating = rating.clamp(0.0, 5.0);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 12,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.star_rounded,
            size: compact ? 15 : 18,
            color: Colors.amber.shade700,
          ),
          const SizedBox(width: 4),
          Text(
            clampedRating.toStringAsFixed(1),
            style: TextStyle(
              fontSize: compact ? 12 : 14,
              fontWeight: FontWeight.w600,
              color: colorScheme.onSecondaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}