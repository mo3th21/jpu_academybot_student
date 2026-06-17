import 'dart:typed_data';

Future<Uint8List?> readFileBytes(String path) async {
  // Web or unsupported platforms: no access to dart:io, return null.
  return null;
}
