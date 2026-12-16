import 'dart:io';

import 'package:flutter/material.dart';

import '../services/place_image_service.dart';

/// Horizontal strip of a place's photos, with an empty state, a loading tile
/// while a photo is being saved, and a fallback when a file cannot be shown.
class PlacePhotoGallery extends StatelessWidget {
  final List<String> imagePaths;
  final bool isSaving;
  final VoidCallback? onAddPhoto;
  final ValueChanged<String>? onRemovePhoto;

  static const double _tileSize = 140;

  const PlacePhotoGallery({
    super.key,
    required this.imagePaths,
    this.isSaving = false,
    this.onAddPhoto,
    this.onRemovePhoto,
  });

  @override
  Widget build(BuildContext context) {
    if (imagePaths.isEmpty && !isSaving) {
      return _EmptyPhotos(onAddPhoto: onAddPhoto);
    }

    return FutureBuilder<Directory>(
      future: PlaceImageService.documentsDirectory(),
      builder: (BuildContext context, AsyncSnapshot<Directory> snapshot) {
        final Directory? docs = snapshot.data;

        return SizedBox(
          height: _tileSize,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: imagePaths.length + (isSaving ? 1 : 0),
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (BuildContext context, int index) {
              if (index == imagePaths.length) {
                return const _PhotoFrame(
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              final String path = imagePaths[index];
              if (docs == null) {
                return _PhotoFrame(
                  child: snapshot.hasError
                      ? const _BrokenPhoto()
                      : const Center(child: CircularProgressIndicator()),
                );
              }

              final File file = PlaceImageService.resolve(docs, path);
              return _PhotoFrame(
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    InkWell(
                      onTap: () => _openViewer(context, docs, index),
                      child: Image.file(
                        file,
                        fit: BoxFit.cover,
                        cacheWidth: 400,
                        errorBuilder: (_, _, _) => const _BrokenPhoto(),
                      ),
                    ),
                    if (onRemovePhoto != null)
                      Positioned(
                        top: 4,
                        right: 4,
                        child: IconButton.filledTonal(
                          visualDensity: VisualDensity.compact,
                          iconSize: 18,
                          tooltip: 'Remove photo',
                          icon: const Icon(Icons.close),
                          onPressed: () => onRemovePhoto!(path),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _openViewer(BuildContext context, Directory docs, int initialIndex) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _PhotoViewer(
          files: imagePaths
              .map((String p) => PlaceImageService.resolve(docs, p))
              .toList(),
          initialIndex: initialIndex,
        ),
      ),
    );
  }
}

class _PhotoFrame extends StatelessWidget {
  final Widget child;

  const _PhotoFrame({required this.child});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: PlacePhotoGallery._tileSize,
        height: PlacePhotoGallery._tileSize,
        color: colorScheme.surfaceContainerHighest,
        child: child,
      ),
    );
  }
}

class _BrokenPhoto extends StatelessWidget {
  const _BrokenPhoto();

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Icon(Icons.broken_image_outlined, color: colorScheme.outline),
        const SizedBox(height: 4),
        Text(
          'Photo unavailable',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }
}

class _EmptyPhotos extends StatelessWidget {
  final VoidCallback? onAddPhoto;

  const _EmptyPhotos({this.onAddPhoto});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Material(
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onAddPhoto,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          child: Column(
            children: <Widget>[
              Icon(Icons.add_photo_alternate_outlined,
                  size: 36, color: colorScheme.outline),
              const SizedBox(height: 8),
              Text('No photos yet', style: textTheme.titleSmall),
              const SizedBox(height: 2),
              Text(
                'Tap to add a photo from your gallery or camera.',
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Full-screen, swipeable and zoomable photo viewer.
class _PhotoViewer extends StatefulWidget {
  final List<File> files;
  final int initialIndex;

  const _PhotoViewer({required this.files, required this.initialIndex});

  @override
  State<_PhotoViewer> createState() => _PhotoViewerState();
}

class _PhotoViewerState extends State<_PhotoViewer> {
  late final PageController _controller =
      PageController(initialPage: widget.initialIndex);
  late int _current = widget.initialIndex;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text('${_current + 1} / ${widget.files.length}'),
      ),
      body: PageView.builder(
        controller: _controller,
        itemCount: widget.files.length,
        onPageChanged: (int index) => setState(() => _current = index),
        itemBuilder: (BuildContext context, int index) {
          return InteractiveViewer(
            maxScale: 4,
            child: Center(
              child: Image.file(
                widget.files[index],
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.broken_image_outlined,
                  color: Colors.white54,
                  size: 48,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
