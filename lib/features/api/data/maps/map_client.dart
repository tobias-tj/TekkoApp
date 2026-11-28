import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:latlong2/latlong.dart';

Future<LatLng?> getCoordinatesFromAddress(String address) async {
  try {
    final apiKey =
        (dotenv.isInitialized ? dotenv.env['KEY_MAPS'] : null)?.trim() ?? '';
    if (apiKey.isEmpty) return null;

    final dio = Dio();
    final response = await dio.get(
      'https://maps.googleapis.com/maps/api/geocode/json',
      queryParameters: {
        'address': address,
        'key': apiKey,
      },
    );

    if (response.statusCode == 200) {
      final data = response.data;
      if (data['status'] == 'OK') {
        final location = data['results'][0]['geometry']['location'];
        return LatLng(location['lat'], location['lng']);
      }
    }
  } catch (_) {
    // Evitar registrar errores HTTP que incluyan queryParameters con la API key
  }

  return null;
}
