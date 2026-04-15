import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class LocationResult {
  final bool success;
  final Position? position;
  final LocationFailureReason? failureReason;
  final String? errorMessage;

  const LocationResult._({
    required this.success,
    this.position,
    this.failureReason,
    this.errorMessage,
  });

  factory LocationResult.success(Position position) =>
      LocationResult._(success: true, position: position);

  factory LocationResult.failure(
      LocationFailureReason reason, String message) =>
      LocationResult._(
          success: false, failureReason: reason, errorMessage: message);
}
enum LocationFailureReason {
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  unknown,
}
class LocationService {
  LocationService._();

  static Future<LocationResult> getCurrentLocation() async {
    final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      debugPrint('Location service is disabled.');
      return LocationResult.failure(
        LocationFailureReason.serviceDisabled,
        'Location service is disabled.',
      );
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      debugPrint('Requesting location permission…');
      permission = await Geolocator.requestPermission();

      if (permission == LocationPermission.denied) {
        debugPrint('Location permission denied by user.');
        return LocationResult.failure(
          LocationFailureReason.permissionDenied,
          'Location permission denied.',
        );
      }
    }

    if (permission == LocationPermission.deniedForever) {
      debugPrint('Location permission permanently denied.');
      return LocationResult.failure(
        LocationFailureReason.permissionDeniedForever,
        'Location permission permanently denied. Please enable it in Settings.',
      );
    }

    try {
      final Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      debugPrint(
        'Current Location → '
            'Lat: ${position.latitude}, '
            'Lng: ${position.longitude}, '
            'Accuracy: ${position.accuracy.toStringAsFixed(1)} m',
      );

      final address = await _getAddressFromCoordinates(
        position.latitude,
        position.longitude,
      );

      debugPrint('Address : $address');

      return LocationResult.success(position);
    } catch (e) {
      return LocationResult.failure(
        LocationFailureReason.unknown,
        e.toString(),
      );
    }
  }

  static Future<String> _getAddressFromCoordinates(
      double latitude, double longitude) async {
    try {
      final List<Placemark> placemarks =
      await placemarkFromCoordinates(latitude, longitude);

      if (placemarks.isNotEmpty) {
        final Placemark place = placemarks.first;
        return '${place.street}, ${place.subLocality}, ${place.locality}, ${place.country}';
      } else {
        return 'No address found';
      }
    } catch (e) {
      debugPrint('Failed to fetch address: $e');
      return 'Failed to fetch address';
    }
  }

  static Future<void> openSettings() => Geolocator.openLocationSettings();

  static Future<void> openAppSettings() => Geolocator.openAppSettings();
}