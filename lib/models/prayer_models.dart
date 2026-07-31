/// Domain models for prayer timings + location.
class PrayerTimings {
  final String fajr;
  final String sunrise; // used as Sahari end
  final String dhuhr;
  final String asr;
  final String maghrib; // Iftar
  final String isha;
  final DateTime date;
  final String timezone;

  const PrayerTimings({
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    required this.date,
    required this.timezone,
  });

  factory PrayerTimings.fromAladhan(Map<String, dynamic> json) {
    final t = (json['timings'] as Map).cast<String, dynamic>();
    DateTime parsedDate;
    final raw = json['date'] as Map?;
    if (raw != null) {
      final readable = raw['readable'] as String?;
      if (readable != null) {
        parsedDate = DateTime.tryParse(readable) ?? DateTime.now();
      } else {
        parsedDate = DateTime.now();
      }
    } else {
      parsedDate = DateTime.now();
    }
    // strip timezone suffix like " (BST)"
    String clean(String v) => v.split(' ').first;
    return PrayerTimings(
      fajr: clean(t['Fajr'] ?? ''),
      sunrise: clean(t['Sunrise'] ?? ''),
      dhuhr: clean(t['Dhuhr'] ?? ''),
      asr: clean(t['Asr'] ?? ''),
      maghrib: clean(t['Maghrib'] ?? ''),
      isha: clean(t['Isha'] ?? ''),
      date: parsedDate,
      timezone: (json['meta'] as Map?)?['timezone']?.toString() ?? 'UTC',
    );
  }
}

/// Resolved location with display name.
class AppLocation {
  final double latitude;
  final double longitude;
  final String district; // Zela
  final String upazila; // Upazela
  final String? displayLabel;

  const AppLocation({
    required this.latitude,
    required this.longitude,
    required this.district,
    required this.upazila,
    this.displayLabel,
  });

  AppLocation copyWith({
    double? latitude,
    double? longitude,
    String? district,
    String? upazila,
    String? displayLabel,
  }) {
    return AppLocation(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      district: district ?? this.district,
      upazila: upazila ?? this.upazila,
      displayLabel: displayLabel ?? this.displayLabel,
    );
  }

  String get title =>
      (displayLabel != null && displayLabel!.isNotEmpty)
          ? displayLabel!
          : '$upazila, $district';
}