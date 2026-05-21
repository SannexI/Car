export 'document_file_opener_stub.dart'
    if (dart.library.html) 'document_file_opener_web.dart'
    if (dart.library.io) 'document_file_opener_io.dart';