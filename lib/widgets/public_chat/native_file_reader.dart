// Conditional export: export dart:io implementation on native platforms, stub on web.
export 'native_file_reader_stub.dart'
    if (dart.library.io) 'native_file_reader_io.dart';
