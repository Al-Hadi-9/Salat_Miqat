import 'dart:async';
import 'dart:math' as math;

import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import '../data/bd_locations.dart';
import '../models/prayer_models.dart';

class LocationService {
  /// Request permission and return current position. Throws on failure
  /// so the UI layer can surface a friendly message.
  static Future<Position> currentPosition() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) {
      throw LocationException('Location services are turned off');
    }

    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    if (perm == LocationPermission.denied ||
        perm == LocationPermission.deniedForever) {
      throw LocationException('Location permission denied');
    }

    // Listen for one fresh position update and then cancel the stream —
    // this guarantees a re-query every call instead of returning whatever
    // last fix Android/iOS already had cached.
    final completer = Completer<Position>();
    final stream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 0,
      ),
    );
    final sub = stream.listen(
      (pos) {
        if (!completer.isCompleted) completer.complete(pos);
      },
      onError: (Object e, StackTrace st) {
        if (!completer.isCompleted) completer.completeError(e, st);
      },
    );
    // Time-box the wait so a slow GPS doesn't hang the UI.
    Timer(const Duration(seconds: 6), () {
      if (!completer.isCompleted) {
        completer.completeError(
          LocationException('GPS timed out — try again outdoors'),
        );
      }
    });
    try {
      return await completer.future;
    } finally {
      await sub.cancel();
    }
  }

  /// Convert a Position into an AppLocation with reverse-geocoded names.
  /// Strategy:
  ///   1. Try the native geocoder (best detail).
  ///   2. If the result is still 'Unknown' (common when the geocoder
  ///      returns no data or returns English names that don't match
  ///      Bangla districts), fall back to the nearest known district
  ///      from `bd_locations.dart` so users in Bangladesh always see a
  ///      real division + district label instead of "Unknown, Unknown".
  static Future<AppLocation> resolve(Position pos) async {
    String district = 'Unknown';
    String upazila = 'Unknown';

    try {
      final placemarks = await placemarkFromCoordinates(
        pos.latitude,
        pos.longitude,
      );
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        district = (p.subAdministrativeArea?.isNotEmpty ?? false)
            ? p.subAdministrativeArea!
            : (p.administrativeArea ?? 'Unknown');
        upazila = (p.locality?.isNotEmpty ?? false)
            ? p.locality!
            : (p.subLocality ?? district);

        // The Android/iOS geocoder frequently returns English names like
        // "Patuakhali District" — strip the suffix so the result reads
        // naturally in the UI.
        district = _stripDistrictSuffix(district);
        if (upazila == district) upazila = 'Unknown';
      }
    } catch (_) {
      // Geocoding can fail silently; fall through to nearest match.
    }

    // If the geocoder couldn't identify a BD district/upazila, resolve
    // from the bundled coordinates so the user sees a real place name.
    if (district == 'Unknown' || upazila == 'Unknown') {
      final nearest = _nearestBangladeshLocation(pos.latitude, pos.longitude);
      if (nearest != null) {
        if (district == 'Unknown') district = nearest.division;
        if (upazila == 'Unknown') upazila = nearest.upazila;
      }
    }

    final parts = <String>[];
    if (upazila.isNotEmpty && upazila != district) parts.add(upazila);
    if (district.isNotEmpty) parts.add(district);
    final label = parts.isEmpty ? null : parts.join(', ');

    return AppLocation(
      latitude: pos.latitude,
      longitude: pos.longitude,
      district: district,
      upazila: upazila,
      displayLabel: label,
    );
  }

  static String _stripDistrictSuffix(String s) {
    var v = s.trim();
    const suffixes = [' District', ' division', ' Division', ' Zila', ' জেলা'];
    for (final sfx in suffixes) {
      if (v.endsWith(sfx)) {
        v = v.substring(0, v.length - sfx.length).trim();
      }
    }
    return v;
  }

  static _NearestMatch? _nearestBangladeshLocation(double lat, double lng) {
    _NearestMatch? best;
    for (final div in BdLocations.divisions) {
      best = _check(div.lat, div.lng, lat, lng,
          _NearestMatch(div.name, div.name), best);
      final list = BdLocations.districts[div.name];
      if (list != null) {
        for (final d in list) {
          best = _check(
            d.lat,
            d.lng,
            lat,
            lng,
            _NearestMatch(div.name, d.name),
            best,
          );
        }
      }
    }
    return best;
  }

  static _NearestMatch? _check(
    double pLat,
    double pLng,
    double lat,
    double lng,
    _NearestMatch candidate,
    _NearestMatch? current,
  ) {
    final d = _distanceKm(pLat, pLng, lat, lng);
    if (current == null || d < current.distanceKm) {
      return _NearestMatch(candidate.division, candidate.upazila)
        ..distanceKm = d;
    }
    return current;
  }

  static double _distanceKm(
      double lat1, double lng1, double lat2, double lng2) {
    const r = 6371.0; // earth radius km
    final dLat = _rad(lat2 - lat1);
    final dLng = _rad(lng2 - lng1);
    final a = (math.sin(dLat / 2) * math.sin(dLat / 2)) +
        math.cos(_rad(lat1)) *
            math.cos(_rad(lat2)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return r * c;
  }

  static double _rad(double deg) => deg * (math.pi / 180.0);
}

class _NearestMatch {
  final String division;
  final String upazila;
  double distanceKm;
  _NearestMatch(this.division, this.upazila) : distanceKm = double.infinity;
}

class LocationException implements Exception {
  final String message;
  LocationException(this.message);
  @override
  String toString() => 'LocationException: $message';
}
