import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Copies a picked image into Application Support so it survives cache
/// cleanup, and returns the new absolute path.
Future<String?> persistBackgroundImage(File source) async {
  try {
    final support = await getApplicationSupportDirectory();
    final directory = Directory('${support.path}/custom_background');
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    await _clearDirectory(directory);

    final dot = source.path.lastIndexOf('.');
    var extension = dot >= 0 ? source.path.substring(dot).toLowerCase() : '.jpg';
    if (!const ['.jpg', '.jpeg', '.png', '.heic', '.webp'].contains(extension)) {
      extension = '.jpg';
    }

    final target = File('${directory.path}/background_${DateTime.now().millisecondsSinceEpoch}$extension');
    await source.copy(target.path);
    return target.path;
  } catch (e) {
    print('persistBackgroundImage failed: $e');
    return null;
  }
}

/// Deletes the current wallpaper and any old copies. Only files inside this
/// app's Application Support directory are touched.
Future<void> deleteBackgroundImage(String path) async {
  try {
    final support = await getApplicationSupportDirectory();
    final directory = Directory('${support.path}/custom_background');
    if (await directory.exists()) {
      await _clearDirectory(directory);
    }
    if (path.isNotEmpty && path.startsWith(support.path)) {
      final file = File(path);
      if (await file.exists()) await file.delete();
    }
  } catch (e) {
    print('deleteBackgroundImage failed: $e');
  }
}

Future<void> _clearDirectory(Directory directory) async {
  if (!await directory.exists()) return;
  await for (final entity in directory.list()) {
    if (entity is File) {
      try {
        await entity.delete();
      } catch (_) {}
    }
  }
}
