import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/widgets.dart';

Widget fileOrMemoryImage(
  Uint8List? bytes,
  String? path, {
  BoxFit fit = BoxFit.cover,
}) {
  if (bytes != null) return Image.memory(bytes, fit: fit);
  if (path != null && path.isNotEmpty) return Image.file(File(path), fit: fit);
  return const SizedBox.shrink();
}
