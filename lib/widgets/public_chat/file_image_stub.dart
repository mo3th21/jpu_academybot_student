import 'dart:typed_data';
import 'package:flutter/widgets.dart';

Widget fileOrMemoryImage(
  Uint8List? bytes,
  String? path, {
  BoxFit fit = BoxFit.cover,
}) {
  if (bytes != null) return Image.memory(bytes, fit: fit);
  // On web we can't use File(path). If no bytes are available, return empty.
  return const SizedBox.shrink();
}
