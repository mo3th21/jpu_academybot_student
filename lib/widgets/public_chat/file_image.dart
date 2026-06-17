// Conditional platform import: use IO implementation on native, stub on web.
export 'file_image_io.dart' if (dart.library.html) 'file_image_stub.dart';
