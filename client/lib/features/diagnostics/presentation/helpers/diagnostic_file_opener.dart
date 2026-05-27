export 'diagnostic_file_opener_stub.dart'
    if (dart.library.html) 'diagnostic_file_opener_web.dart'
    if (dart.library.io) 'diagnostic_file_opener_io.dart';