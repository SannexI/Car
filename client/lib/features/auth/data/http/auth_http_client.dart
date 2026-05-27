import 'package:http/http.dart' as http;

import 'auth_http_client_stub.dart'
    if (dart.library.html) 'auth_http_client_web.dart';

http.Client createAuthHttpClient() {
  return createPlatformAuthHttpClient();
}