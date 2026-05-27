import 'package:http/browser_client.dart';
import 'package:http/http.dart' as http;

http.Client createPlatformAuthHttpClient() {
  return BrowserClient()..withCredentials = true;
}