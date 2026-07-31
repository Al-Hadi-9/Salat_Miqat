/// Bangladesh administrative divisions used for manual location override.
/// Coordinates are district headquarters (approx) — accurate enough for
/// prayer-time calculation. The Aladhan API is used for actual timings.
class BdDivision {
  final String name;
  final List<({String name, double lat, double lng})> districts;
  const BdDivision(this.name, this.districts);
}

/// Bangladesh administrative divisions and districts used for the manual
/// location picker. The picker is intentionally two-step (Division → District);
/// if a finer-grained upazila is needed in future it can be added without
/// changing the picker UI. Coordinates are district headquarters (approx)
/// and are accurate enough for Aladhan prayer-time calculation.
class BdLocations {
  static const List<({String name, double lat, double lng})> divisions = [
    (name: 'Dhaka', lat: 23.8103, lng: 90.4125),
    (name: 'Chattogram', lat: 22.3569, lng: 91.7832),
    (name: 'Rajshahi', lat: 24.3745, lng: 88.6042),
    (name: 'Khulna', lat: 22.8456, lng: 89.5403),
    (name: 'Barishal', lat: 22.7010, lng: 90.3535),
    (name: 'Sylhet', lat: 24.8949, lng: 91.8687),
    (name: 'Rangpur', lat: 25.7439, lng: 89.2752),
    (name: 'Mymensingh', lat: 24.7471, lng: 90.4203),
  ];

  static final Map<String, List<({String name, double lat, double lng})>>
  districts = {
    'Dhaka': const [
      (name: 'Dhaka', lat: 23.8103, lng: 90.4125),
      (name: 'Gazipur', lat: 24.0023, lng: 90.4264),
      (name: 'Narayanganj', lat: 23.6238, lng: 90.4997),
      (name: 'Manikganj', lat: 23.8617, lng: 90.0003),
      (name: 'Munshiganj', lat: 23.5422, lng: 90.5305),
      (name: 'Narsingdi', lat: 23.9322, lng: 90.7150),
      (name: 'Tangail', lat: 24.2513, lng: 89.9167),
      (name: 'Faridpur', lat: 23.6070, lng: 89.8429),
      (name: 'Gopalganj', lat: 23.0050, lng: 89.8266),
      (name: 'Kishoreganj', lat: 24.4449, lng: 90.7766),
      (name: 'Madaripur', lat: 23.1641, lng: 90.1897),
      (name: 'Rajbari', lat: 23.7574, lng: 89.6447),
      (name: 'Shariatpur', lat: 23.2103, lng: 90.3509),
    ],
    'Chattogram': const [
      (name: 'Chattogram', lat: 22.3569, lng: 91.7832),
      (name: "Cox's Bazar", lat: 21.4272, lng: 92.0058),
      (name: 'Comilla', lat: 23.4607, lng: 91.1809),
      (name: 'Feni', lat: 23.0159, lng: 91.3976),
      (name: 'Brahmanbaria', lat: 23.9571, lng: 91.1116),
      (name: 'Chandpur', lat: 23.2333, lng: 90.6717),
      (name: 'Lakshmipur', lat: 22.9447, lng: 90.8415),
      (name: 'Noakhali', lat: 22.8697, lng: 91.0994),
      (name: 'Khagrachhari', lat: 23.1193, lng: 91.9847),
      (name: 'Rangamati', lat: 22.7324, lng: 92.2985),
      (name: 'Bandarban', lat: 22.1953, lng: 92.2184),
    ],
    'Rajshahi': const [
      (name: 'Rajshahi', lat: 24.3745, lng: 88.6042),
      (name: 'Bogura', lat: 24.8465, lng: 89.3776),
      (name: 'Pabna', lat: 24.0064, lng: 89.2372),
      (name: 'Sirajganj', lat: 24.4533, lng: 89.7006),
      (name: 'Natore', lat: 24.4206, lng: 89.0006),
      (name: 'Naogaon', lat: 24.7936, lng: 88.9318),
      (name: 'Chapainawabganj', lat: 24.5965, lng: 88.2775),
      (name: 'Joypurhat', lat: 25.0967, lng: 89.0227),
    ],
    'Khulna': const [
      (name: 'Khulna', lat: 22.8456, lng: 89.5403),
      (name: 'Jessore', lat: 23.1664, lng: 89.2081),
      (name: 'Satkhira', lat: 22.7185, lng: 89.0705),
      (name: 'Bagerhat', lat: 22.6516, lng: 89.7859),
      (name: 'Kushtia', lat: 23.9013, lng: 89.1202),
      (name: 'Chuadanga', lat: 23.6401, lng: 88.8420),
      (name: 'Meherpur', lat: 23.7622, lng: 88.6318),
      (name: 'Magura', lat: 23.4873, lng: 89.4196),
      (name: 'Jhenaidah', lat: 23.5448, lng: 89.1539),
    ],
    'Barishal': const [
      (name: 'Barishal', lat: 22.7010, lng: 90.3535),
      (name: 'Patuakhali', lat: 22.3596, lng: 90.3298),
      (name: 'Bhola', lat: 22.6859, lng: 90.6481),
      (name: 'Pirojpur', lat: 22.5841, lng: 89.9749),
      (name: 'Jhalokati', lat: 22.6406, lng: 90.1987),
      (name: 'Barguna', lat: 22.0953, lng: 90.1121),
    ],
    'Sylhet': const [
      (name: 'Sylhet', lat: 24.8949, lng: 91.8687),
      (name: 'Moulvibazar', lat: 24.4821, lng: 91.7774),
      (name: 'Habiganj', lat: 24.3745, lng: 91.4155),
      (name: 'Sunamganj', lat: 25.0658, lng: 91.3950),
    ],
    'Rangpur': const [
      (name: 'Rangpur', lat: 25.7439, lng: 89.2752),
      (name: 'Dinajpur', lat: 25.6279, lng: 88.6332),
      (name: 'Kurigram', lat: 25.8054, lng: 89.6362),
      (name: 'Gaibandha', lat: 25.3288, lng: 89.5430),
      (name: 'Thakurgaon', lat: 26.0336, lng: 88.4696),
      (name: 'Panchagarh', lat: 26.3339, lng: 88.5520),
      (name: 'Nilphamari', lat: 25.9317, lng: 88.8560),
      (name: 'Lalmonirhat', lat: 25.9122, lng: 89.4547),
    ],
    'Mymensingh': const [
      (name: 'Mymensingh', lat: 24.7471, lng: 90.4203),
      (name: 'Jamalpur', lat: 24.9375, lng: 89.9378),
      (name: 'Sherpur', lat: 25.0203, lng: 90.0153),
      (name: 'Netrokona', lat: 24.8709, lng: 90.7289),
    ],
  };

  /// Returns the division that contains the given district, or null.
  static String? divisionOf(String district) {
    for (final entry in districts.entries) {
      if (entry.value.any((d) => d.name == district)) {
        return entry.key;
      }
    }
    return null;
  }
}