import 'dart:async';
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
      LocationFailureReason reason,
      String message,
      ) =>
      LocationResult._(
        success: false,
        failureReason: reason,
        errorMessage: message,
      );
}


enum LocationFailureReason {
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  unknown,
}


class GeofenceService {
  GeofenceService._();

  static const double radiusMeters = 100.0;

  static const double fixedLat = 28.5291554;
  static const double fixedLng = 77.403175;

  static StreamSubscription<Position>? _positionSubscription;

  static final StreamController<bool> _breachController =
  StreamController<bool>.broadcast();

  static Stream<bool> get breachStream => _breachController.stream;

  static bool _isOutside = false;

  static void startMonitoring() {
    _positionSubscription?.cancel();

    const LocationSettings settings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10,
    );

    _positionSubscription =
        Geolocator.getPositionStream(locationSettings: settings)
            .listen((Position current) {
          final double distance = Geolocator.distanceBetween(
            fixedLat,
            fixedLng,
            current.latitude,
            current.longitude,
          );

          debugPrint(
            'Distance: =================> ${distance.toStringAsFixed(1)} m '
                '(limit: $radiusMeters m)',
          );

          if (distance > radiusMeters && !_isOutside) {
            _isOutside = true;
            debugPrint('[GeofenceService]  Boundary breached');
            _breachController.add(true);
          } else if (distance <= radiusMeters) {
            _isOutside = false;
          }
        });

    debugPrint(
      'Monitoring started =================> '
          'Lat: $fixedLat, Lng: $fixedLng',
    );
  }

  static void stopMonitoring() {
    _positionSubscription?.cancel();
    _positionSubscription = null;
    _isOutside = false;
    debugPrint('[GeofenceService] Monitoring stopped.');
  }
}


class LocationService {
  LocationService._();

  static Future<LocationResult> getCurrentLocation() async {
    final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return LocationResult.failure(
        LocationFailureReason.serviceDisabled,
        'Location service is disabled.',
      );
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();

      if (permission == LocationPermission.denied) {
        return LocationResult.failure(
          LocationFailureReason.permissionDenied,
          'Location permission denied.',
        );
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return LocationResult.failure(
        LocationFailureReason.permissionDeniedForever,
        'Permission permanently denied.',
      );
    }

    try {
      final Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      debugPrint(
        '[LocationService] Current → '
            '${position.latitude}, ${position.longitude}',
      );

      _getAddress(position);

      GeofenceService.startMonitoring();

      return LocationResult.success(position);
    } catch (e) {
      return LocationResult.failure(
        LocationFailureReason.unknown,
        e.toString(),
      );
    }
  }

  static Future<void> _getAddress(Position position) async {
    try {
      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        debugPrint(
          '[LocationService] Address: '
              '${p.street}, ${p.locality}, ${p.country}',
        );
      }
    } catch (e) {
      debugPrint('[LocationService] Address error: $e');
    }
  }

  static Future<void> openSettings() => Geolocator.openLocationSettings();
  static Future<void> openAppSettings() => Geolocator.openAppSettings();
}