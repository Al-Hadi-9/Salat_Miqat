import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/prayer_models.dart';

/// Wrapper around the free Aladhan prayer-times API.
/// Docs: https://aladhan.com/prayer-times-api
class AladhanApi {
  static const _base = 'https://api.aladhan.com/v1';

  /// Fetch today's timings by coordinates.
  /// [method] is the calculation method id. Defaults to University of
  /// Islamic Sciences, Karachi (1) — widely used across Bangladesh.
  static Future<PrayerTimings> fetchByCoordinates({
    required double lat,
    required double lng,
    int method = 1,
    String school = '1', // 1 = Hanafi (Asr), 0 = Standard
  }) async {
    final uri = Uri.parse(
      '$_base/timings/today'
      '?latitude=$lat'
      '&longitude=$lng'
      '&method=$method'
      '&school=$school'
      '&timeformat=24',
    );
    final res = await http.get(uri).timeout(const Duration(seconds: 12));
    if (res.statusCode != 200) {
      throw AladhanException('API error ${res.statusCode}');
    }
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    final data = body['data'] as Map<String, dynamic>?;
    if (data == null) {
      throw AladhanException('Malformed response');
    }
    return PrayerTimings.fromAladhan(data);
  }

  /// Fetch timings for a specific date (used for "tomorrow" Sahari/Iftar).
  static Future<PrayerTimings> fetchByDate({
    required double lat,
    required double lng,
    required DateTime date,
    int method = 1,
    String school = '1',
  }) async {
    final dd = date.day.toString().padLeft(2, '0');
    final mm = date.month.toString().padLeft(2, '0');
    final yyyy = date.year.toString();
    final uri = Uri.parse(
      '$_base/timings/$dd-$mm-$yyyy'
      '?latitude=$lat'
      '&longitude=$lng'
      '&method=$method'
      '&school=$school'
      '&timeformat=24',
    );
    final res = await http.get(uri).timeout(const Duration(seconds: 12));
    if (res.statusCode != 200) {
      throw AladhanException('API error ${res.statusCode}');
    }
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    final data = body['data'] as Map<String, dynamic>?;
    if (data == null) {
      throw AladhanException('Malformed response');
    }
    return PrayerTimings.fromAladhan(data);
  }
}

class AladhanException implements Exception {
  final String message;
  AladhanException(this.message);
  @override
  String toString() => 'AladhanException: $message';
}