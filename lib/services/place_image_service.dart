import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

/// Picks place photos and keeps them as files in the app documents directory.
///
/// Only a relative path (e.g. `place_images/1734000000000.jpg`) is stored in
/// the [Place] model, so the list stays small in SharedPreferences and the
/// paths still work if the OS moves the app's storage folder.
class PlaceImageService {
  PlaceImageService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  static const String _folder = 'place_images';

  final ImagePicker _picker;

  static Future<Directory>? _documentsDir;

  /// The app documents directory, looked up once and then cached.
  static Future<Directory> documentsDirectory() {
    return _documentsDir ??= getApplicationDocumentsDirectory();
  }

  /// Turns a stored relative path into a [File] on this device.
  static File resolve(Directory documentsDir, String relativePath) {
    return File('${documentsDir.path}/$relativePath');
  }

  /// Lets the user pick a photo and copies it into app storage.
  ///
  /// Returns the relative path to store on the place, or `null` if the user
  /// cancelled. Throws a [PlatformException] when access is denied and a
  /// [FileSystemException] when the copy fails.
  Future<String?> pickAndSave(ImageSource source) async {
    final XFile? picked = await _picker.pickImage(
      source: source,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 85,
    );
    if (picked == null) return null;

    final Directory docs = await documentsDirectory();
    final Directory folder = Directory('${docs.path}/$_folder');
    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }

    final String extension = _extensionOf(picked.path);
    final String relativePath =
        '$_folder/${DateTime.now().microsecondsSinceEpoch}$extension';
    await picked.saveTo(resolve(docs, relativePath).path);
    return relativePath;
  }

  /// Deletes stored photo files. Missing files are ignored.
  Future<void> deleteImages(Iterable<String> relativePaths) async {
    if (relativePaths.isEmpty) return;
    final Directory docs = await documentsDirectory();
    for (final String path in relativePaths) {
      final File file = resolve(docs, path);
      try {
        if (await file.exists()) {
          await file.delete();
        }
      } on FileSystemException {
        // A leftover file is harmless; the place no longer refers to it.
      }
    }
  }

  static String _extensionOf(String path) {
    final int dot = path.lastIndexOf('.');
    final int slash = path.lastIndexOf(RegExp(r'[/\\]'));
    if (dot <= slash || dot == path.length - 1) return '.jpg';
    return path.substring(dot).toLowerCase();
  }
}
