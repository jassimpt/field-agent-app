import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:image_picker/image_picker.dart';

class ShopPhotoService {
  ShopPhotoService(this._directory);

  final Directory _directory;

  Future<Uint8List?> pick(ImageSource source) async {
    final image = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 82,
      requestFullMetadata: false,
    );
    if (image == null) return null;
    final bytes = await image.readAsBytes();
    final codec = await ui.instantiateImageCodec(bytes, targetWidth: 32);
    try {
      final frame = await codec.getNextFrame();
      frame.image.dispose();
      return bytes;
    } finally {
      codec.dispose();
    }
  }

  File file(String name) => File('${_directory.path}/$name');

  Future<File> create(String name) async {
    await _directory.create(recursive: true);
    return file(name).create(exclusive: true);
  }
}
