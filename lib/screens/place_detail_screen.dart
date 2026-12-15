import 'package:flutter/material.dart';
import '../models/place.dart';
import '../widgets/rating_pill.dart';

/// Displays the full details of a single [Place] along with actions to
/// toggle favourite status, edit the place, or delete it with confirmation.
class PlaceDetailScreen extends StatelessWidget {
  final Place place;
  final VoidCallback onToggleFavourite;
  final VoidCallback onEdit;
  final VoidCallback onDeleteConfirmed;

  const PlaceDetailScreen({
    super.key,
    required this.place,
    required this.onToggleFavourite,
    required this.onEdit,
    required this.onDeleteConfirmed,
  });

  /// Shows a confirmation dialog before permanently deleting the place.
  Future<void> _confirmDelete(BuildContext context) async {
    final bool? shouldDelete = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          icon: Icon(
            Icons.warning_amber_rounded,
            color: Theme.of(dialogContext).colorScheme.error,
          ),
          title: const Text('Delete Campus Place?'),
          content: Text(
            'Are you sure you want to delete "${place.name}"? This action cannot be undone.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(dialogContext).colorScheme.error,
                foregroundColor: Theme.of(dialogContext).colorScheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (shouldDelete == true && context.mounted) {
      onDeleteConfirmed();
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(place.name),
        actions: <Widget>[
          IconButton(
            tooltip: place.isFavourite
                ? 'Remove from Favourites'
                : 'Add to Favourites',
            onPressed: onToggleFavourite,
            icon: Icon(
              place.isFavourite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: place.isFavourite ? Colors.redAccent : null,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Category badge + reusable RatingPill (standard size)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Chip(
                    avatar: const Icon(Icons.category_outlined, size: 18),
                    label: Text(place.category),
                  ),
                  RatingPill(rating: place.rating),
                ],
              ),
              const SizedBox(height: 16),

              // Main details card
              Card(
                elevation: 0,
                color: colorScheme.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: colorScheme.outlineVariant),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _DetailInfoRow(
                        icon: Icons.apartment_outlined,
                        label: 'Building',
                        value: place.building,
                      ),
                      const Divider(height: 24),
                      _DetailInfoRow(
                        icon: Icons.room_outlined,
                        label: 'Location',
                        value: place.location,
                      ),
                      const Divider(height: 24),
                      _DetailInfoRow(
                        icon: Icons.favorite_outline,
                        label: 'Status',
                        value: place.isFavourite
                            ? 'Saved in Favourites'
                            : 'Not in Favourites',
                      ),
                      const Divider(height: 24),
                      Text(
                        'Notes',
                        style: textTheme.labelLarge?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        place.notes.trim().isEmpty
                            ? 'No additional notes for this spot.'
                            : place.notes,
                        style: textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),

              // Action buttons: Edit & Delete
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onEdit,
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Edit'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: colorScheme.error,
                        foregroundColor: colorScheme.onError,
                      ),
                      onPressed: () => _confirmDelete(context),
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Delete'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Helper row widget displaying an icon, bold label, and value inside the card.
class _DetailInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 20, color: colorScheme.primary),
        const SizedBox(width: 12),
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        Expanded(
          child: Text(value),
        ),
      ],
    );
  }
}