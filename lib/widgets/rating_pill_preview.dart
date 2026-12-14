import 'package:flutter/material.dart';
import 'rating_pill.dart';

/// Temporary preview screen demonstrating [RatingPill] in both compact and
/// standard sizes alongside existing persisted places.
class RatingPillPreviewScreen extends StatelessWidget {
  const RatingPillPreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Feature 2: RatingPill Preview'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Standard Size (Detail View Style)',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            const Row(
              children: [
                RatingPill(rating: 4.8),
                SizedBox(width: 10),
                RatingPill(rating: 4.2),
                SizedBox(width: 10),
                RatingPill(rating: 3.5),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              'Compact Size (List Tile Style)',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            const Card(
              child: ListTile(
                title: Text('Kulliyyah Cafe'),
                subtitle: Text('Cafes • Block A'),
                trailing: RatingPill(rating: 4.5, compact: true),
              ),
            ),
            const Card(
              child: ListTile(
                title: Text('KICT Student Lounge'),
                subtitle: Text('Study Areas • KICT Main Block'),
                trailing: RatingPill(rating: 4.8, compact: true),
              ),
            ),
          ],
        ),
      ),
    );
  }
}