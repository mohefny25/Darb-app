import 'dart:async';
import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class LocationResult {
  final double lat;
  final double lng;
  final String address;

  const LocationResult({required this.lat, required this.lng, required this.address});

  LatLng get latLng => LatLng(lat, lng);

  String get coordinateFallback =>
      '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}';
}

class LocationService {
  static const _userAgent = 'DarbApp/1.0';
  static const _defaultCenter = LatLng(30.0444, 31.2357); // Cairo

  static LatLng get defaultCenter => _defaultCenter;

  // ── GPS ──────────────────────────────────────────────────────────────────

  static Future<bool> isServiceEnabled() async {
    try {
      return await Geolocator.isLocationServiceEnabled();
    } catch (_) {
      return false;
    }
  }

  static Future<LocationPermission> checkPermission() async {
    try {
      return await Geolocator.checkPermission();
    } catch (_) {
      return LocationPermission.denied;
    }
  }

  static Future<LocationPermission> requestPermission() async {
    try {
      return await Geolocator.requestPermission();
    } catch (_) {
      return LocationPermission.denied;
    }
  }

  static Future<void> openSettings() async {
    try {
      await Geolocator.openLocationSettings();
    } catch (_) {}
  }

  static Future<Position?> getCurrentPosition() async {
    try {
      final serviceEnabled = await isServiceEnabled();
      if (!serviceEnabled) return null;

      LocationPermission permission = await checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }

      // Upgrade to "always" (background) if only whileInUse was granted
      if (permission == LocationPermission.whileInUse) {
        await requestPermission(); // system shows "Allow all the time" prompt
      }

      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 8),
        ),
      );
    } catch (_) {
      return null;
    }
  }

  // ── Nominatim Reverse Geocoding ───────────────────────────────────────────

  static Future<String> reverseGeocode(double lat, double lng) async {
    try {
      final uri = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse'
        '?format=json&lat=$lat&lon=$lng&zoom=18&addressdetails=1',
      );
      final response = await http
          .get(uri, headers: {'User-Agent': _userAgent, 'Accept-Language': 'ar,en'})
          .timeout(const Duration(seconds: 6));

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        return data['display_name'] as String? ??
            '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}';
      }
    } catch (_) {}
    return '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}';
  }

  // Egypt bounding box: SW(22.0, 24.7) → NE(31.83, 37.0)
  static const _egyptW = 24.7;
  static const _egyptE = 37.0;
  static const _egyptS = 22.0;
  static const _egyptN = 31.83;

  // ── Nominatim Forward Search ──────────────────────────────────────────────
  // Pass [near] to bias results towards the user's current location.
  static Future<List<LocationResult>> searchPlaces(
    String query, {
    LatLng? near,
  }) async {
    if (query.trim().length < 2) return [];
    try {
      // Narrow viewbox around user (±0.4°) for local bias; fall back to Egypt.
      final double w, n, e, s;
      if (near != null) {
        const pad = 0.4;
        w = (near.longitude - pad).clamp(_egyptW, _egyptE);
        n = (near.latitude + pad).clamp(_egyptS, _egyptN);
        e = (near.longitude + pad).clamp(_egyptW, _egyptE);
        s = (near.latitude - pad).clamp(_egyptS, _egyptN);
      } else {
        w = _egyptW; n = _egyptN; e = _egyptE; s = _egyptS;
      }

      final uri = Uri.parse(
        'https://nominatim.openstreetmap.org/search'
        '?format=json'
        '&q=${Uri.encodeComponent(query)}'
        '&limit=6'
        '&countrycodes=eg'
        '&viewbox=$w,$n,$e,$s',
      );
      final response = await http
          .get(uri, headers: {'User-Agent': _userAgent, 'Accept-Language': 'ar,en'})
          .timeout(const Duration(seconds: 6));

      if (response.statusCode == 200) {
        final list = json.decode(response.body) as List<dynamic>;
        return list.map((item) {
          final m = item as Map<String, dynamic>;
          return LocationResult(
            lat: double.parse(m['lat'].toString()),
            lng: double.parse(m['lon'].toString()),
            address: m['display_name'] as String? ?? '',
          );
        }).toList();
      }
    } catch (_) {}
    return [];
  }
}
