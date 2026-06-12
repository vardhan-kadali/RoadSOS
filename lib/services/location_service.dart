import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import '../features/auth/auth_service.dart';
import '../core/utils/constants.dart';

class LocationService {
  static final String baseUrl = AppConstants.baseUrl;

  static Future<Position> getCurrentLocation() async {

    LocationPermission permission =
        await Geolocator.requestPermission();

    if (permission == LocationPermission.denied) {
      permission =
          await Geolocator.requestPermission();
    }

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  // Send current location to backend
  static Future<bool> sendLocation(Position pos) async {
    final token = await AuthService.getToken();
    if (token == null) return false;

    final response = await http.post(
      Uri.parse('$baseUrl/location/update'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'latitude': pos.latitude,
        'longitude': pos.longitude,
        'timestamp': DateTime.now().toIso8601String(),
      }),
    );

    return response.statusCode == 201 || response.statusCode == 200;
  }
}