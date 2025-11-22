import 'package:dio/dio.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import '../utils/constants.dart';

class NavigationService {
  final Dio _dio = Dio();
  final String _baseUrl =
      'https://maps.googleapis.com/maps/api/directions/json';

  Future<Map<String, dynamic>?> getDirections(
    LatLng origin,
    String destination,
  ) async {
    try {
      final response = await _dio.get(
        _baseUrl,
        queryParameters: {
          'origin': '${origin.latitude},${origin.longitude}',
          'destination': destination,
          'mode': 'walking',
          'key': AppConstants.googleMapsApiKey,
        },
      );

      if (response.statusCode == 200 && response.data['status'] == 'OK') {
        return response.data;
      } else {
        print('Directions API Error: ${response.data}');
        return null;
      }
    } catch (e) {
      print('Dio Error: $e');
      return null;
    }
  }

  List<LatLng> decodePolyline(String encodedPolyline) {
    PolylinePoints polylinePoints = PolylinePoints();
    List<PointLatLng> result = polylinePoints.decodePolyline(encodedPolyline);
    return result
        .map((point) => LatLng(point.latitude, point.longitude))
        .toList();
  }
}
