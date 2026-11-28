import 'package:flutter_dotenv/flutter_dotenv.dart';

class MapConstants {
  static const String userAgentPackageName = 'com.yvagacore.tekko';

  static String get streetsTileUrlTemplate {
    final key = (dotenv.isInitialized ? dotenv.env['MAPTILER_KEY'] : null)?.trim() ?? '';
    return 'https://api.maptiler.com/maps/streets/{z}/{x}/{y}.png?key=$key';
  }
}
