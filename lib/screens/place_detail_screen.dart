import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../models/place.dart';
import '../services/place_image_service.dart';
import '../widgets/place_photo_gallery.dart';
import '../widgets/rating_pill.dart';

/// Displays the full details of a single [Place] along with actions to
/// toggle favourite status, add or remove photos, edit the place, or delete
/// it with confirmation.
class PlaceDetailScreen extends StatefulWidget {
  final Place place;
  final VoidCallback onToggleFavourite;
  final VoidCallback onEdit;
  final VoidCallback onDeleteConfirmed;

  /// Saves the place's new list of photo paths. Completes once persisted.
  final Future<void> Function(List<String> imagePaths) onImagesChanged;

  /// Override for tests; defaults to a real [PlaceImageService].
  final PlaceImageService? imageService;

  const PlaceDetailScreen({
    super.key,
    required this.place,
    required this.onToggleFavourite,
    required this.onEdit,
    required this.onDeleteConfirmed,
    required this.onImagesChanged,
    this.imageService,
  });

  @override
  State<PlaceDetailScreen> createState() => _PlaceDetailScreenState();
}

class _PlaceDetailScreenState extends State<PlaceDetailScreen> {
  late final PlaceImageService _imageService =
      widget.imageService ?? PlaceImageService();

  bool _isSavingPhoto = false;

  Place get place => widget.place;

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// Asks whether to use the camera or the gallery, then saves the photo.
  Future<void> _addPhoto() async {
    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Choose from Gallery'),
                onTap: () =>
                    Navigator.of(sheetContext).pop(ImageSource.gallery),
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: const Text('Take a Photo'),
                onTap: () => Navigator.of(sheetContext).pop(ImageSource.camera),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
    if (source == null || !mounted) return;

    setState(() => _isSavingPhoto = true);
    try {
      final String? savedPath = await _imageService.pickAndSave(source);
      if (savedPath == null) return; // User cancelled the picker.

      await widget.onImagesChanged(<String>[...place.imagePaths, savedPath]);
      _showMessage('Photo added.');
    } on PlatformException catch (error) {
      _showMessage(_pickerErrorMessage(error, source));
    } on FileSystemException {
      _showMessage('Could not save the photo on this device. Please try again.');
    } catch (_) {
      _showMessage('Something went wrong while adding the photo.');
    } finally {
      if (mounted) setState(() => _isSavingPhoto = false);
    }
  }

  String _pickerErrorMessage(PlatformException error, ImageSource source) {
    switch (error.code) {
      case 'photo_access_denied':
        return 'Photo access was denied. Allow it in your phone Settings to add photos.';
      case 'camera_access_denied':
        return 'Camera access was denied. Allow it in your phone Settings to take photos.';
      case 'no_available_camera':
        return 'No camera is available on this device.';
      default:
        return source == ImageSource.camera
            ? 'Could not open the camera.'
            : 'Could not open the gallery.';
    }
  }

  Future<void> _removePhoto(String relativePath) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Remove Photo?'),
          content: const Text('This photo will be removed from this place.'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !mounted) return;

    setState(() => _isSavingPhoto = true);
    try {
      await widget.onImagesChanged(
        place.imagePaths.where((String p) => p != relativePath).toList(),
      );
      await _imageService.deleteImages(<String>[relativePath]);
      _showMessage('Photo removed.');
    } catch (_) {
      _showMessage('Could not remove the photo. Please try again.');
    } finally {
      if (mounted) setState(() => _isSavingPhoto = false);
    }
  }

  /// Shows a confirmation dialog before permanently deleting the place.
  Future<void> _confirmDelete() async {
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

    if (shouldDelete == true && mounted) {
      widget.onDeleteConfirmed();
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
            onPressed: widget.onToggleFavourite,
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
        child: SingleChildScrollView(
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

              // Photos section
              Row(
                children: <Widget>[
                  Icon(Icons.photo_library_outlined,
                      size: 20, color: colorScheme.primary),
                  const SizedBox(width: 8),
                  Text(
                    place.imagePaths.isEmpty
                        ? 'Photos'
                        : 'Photos (${place.imagePaths.length})',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  FilledButton.tonalIcon(
                    onPressed: _isSavingPhoto ? null : _addPhoto,
                    icon: const Icon(Icons.add_a_photo_outlined, size: 18),
                    label: const Text('Add Photo'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              PlacePhotoGallery(
                imagePaths: place.imagePaths,
                isSaving: _isSavingPhoto,
                onAddPhoto: _isSavingPhoto ? null : _addPhoto,
                onRemovePhoto: _isSavingPhoto ? null : _removePhoto,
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
            ],
          ),
        ),
      ),

      // Action buttons: Edit & Delete, pinned below the scrollable content
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: widget.onEdit,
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
                  onPressed: _confirmDelete,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete'),
                ),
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
