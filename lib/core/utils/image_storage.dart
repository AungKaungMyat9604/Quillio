import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class ImageStorage {
  static Future<Directory> imagesDir() async {
    final root = await getApplicationDocumentsDirectory();
    final d = Directory(p.join(root.path, 'post_images'));
    if (!await d.exists()) {
      await d.create(recursive: true);
    }
    return d;
  }

  /// Returns absolute path to the copied file.
  static Future<String> copyPickedFile(String sourcePath) async {
    final dir = await imagesDir();
    final name =
        '${DateTime.now().millisecondsSinceEpoch}_${p.basename(sourcePath)}';
    final destPath = p.join(dir.path, name);
    final dest = await File(sourcePath).copy(destPath);
    return dest.path;
  }

  static Future<void> deleteFileIfExists(String path) async {
    final f = File(path);
    if (await f.exists()) {
      await f.delete();
    }
  }
}
