import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app_theme.dart';
import '../models/prayer_models.dart';
import '../services/aladhan_api.dart';
import '../services/location_service.dart';
import '../widgets/location_picker.dart';
import '../widgets/section_card.dart';

const String _baseUrl = "https://bdappsdigitalapps.com/NADB26065/";

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  AppLocation? _location;
  PrayerTimings? _today;
  PrayerTimings? _tomorrow;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final pos = await LocationService.currentPosition();
      final loc = await LocationService.resolve(pos);
      await _loadTimings(loc);
    } catch (e) {
      // Fallback to Dhaka if GPS fails on first launch.
      final fallback = AppLocation(
        latitude: 23.8103,
        longitude: 90.4125,
        district: 'Dhaka',
        upazila: 'Dhaka',
        displayLabel: 'Dhaka (default)',
      );
      try {
        await _loadTimings(fallback);
      } catch (e2) {
        setState(() => _error = e2.toString());
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadTimings(AppLocation loc) async {
    setState(() {
      _loading = true;
      _error = null;
      _location = loc;
    });
    try {
      // Fire both requests in parallel — they're independent network calls.
      final tomorrowCall = AladhanApi.fetchByDate(
        lat: loc.latitude,
        lng: loc.longitude,
        date: DateTime.now().add(const Duration(days: 1)),
      ).then<PrayerTimings?>((v) => v).catchError((_) => null);
      final today = await AladhanApi.fetchByCoordinates(
        lat: loc.latitude,
        lng: loc.longitude,
      );
      final tomorrow = await tomorrowCall;
      setState(() {
        _today = today;
        _tomorrow = tomorrow;
      });
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _pickLocation() async {
    final result = await LocationPickerSheet.show(context, current: _location);
    if (result != null) {
      await _loadTimings(result);
    }
  }

  Future<void> _useGps() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final pos = await LocationService.currentPosition();
      final loc = await LocationService.resolve(pos);
      if (!mounted) return;
      await _loadTimings(loc);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _unsubscribe() async {
    final prefs = await SharedPreferences.getInstance();
    final phone = prefs.getString('userPhone') ?? '';

    if (phone.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Phone not found!'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Unsubscribing'),
        content: const Text('Are you sure?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    if (!mounted) return;

    // Hold a flag so we can reliably close the loader.
    bool loaderOpen = true;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => PopScope(
        canPop: false,
        child: const Center(child: CircularProgressIndicator()),
      ),
    );

    Future<void> closeLoader() async {
      if (!loaderOpen) return;
      loaderOpen = false;
      if (!mounted) return;
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
    }

    try {
      final res = await http
          .post(
            Uri.parse('${_baseUrl}unsubscribe.php'),
            headers: const {
              'User-Agent': 'SalatMiqat/1.0 (Flutter)',
              'Accept': 'application/json',
            },
            body: {'user_mobile': phone},
          )
          .timeout(const Duration(seconds: 20));

      if (!mounted) return;
      await closeLoader();

      if (res.statusCode != 200) {
        throw Exception('HTTP ${res.statusCode}');
      }

      final dynamic decoded = jsonDecode(res.body);
      if (decoded is! Map<String, dynamic>) {
        throw Exception('Unexpected response shape');
      }
      final data = decoded;
      final statusCode = data['statusCode']?.toString() ?? '';
      final statusDetail = data['statusDetail']?.toString() ?? '';
      final successFlag = data['success'] == true;
      final subscriptionStatus =
          (data['subscriptionStatus']?.toString() ?? '').toUpperCase();

      final success = successFlag ||
          statusCode == 'S1000' ||
          subscriptionStatus == 'UNREGISTERED';

      if (success) {
        // Clear auth state before navigating so the cold-start guard in
        // main.dart doesn't read a stale `isLoggedIn` flag.
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isLoggedIn', false);
        await prefs.remove('userPhone');

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unsubscribing success!'),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.of(context).pushNamedAndRemoveUntil(
          '/login',
          (route) => false,
        );
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(statusDetail.isNotEmpty
                ? statusDetail
                : 'Unsubscribing failed'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } on TimeoutException {
      if (!mounted) return;
      await closeLoader();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Timeout error!'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      await closeLoader();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Network error: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  String _todayLabel() {
    final now = DateTime.now();
    return DateFormat('EEEE, d MMM yyyy').format(now);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DrawerHeader(
                decoration: const BoxDecoration(color: Colors.white),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      padding: const EdgeInsets.all(6),
                      child: Image.asset(
                        'lib/assets/app_icon.png',
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(
                          Icons.mosque_outlined,
                          size: 48,
                          color: Color(0xFF1F6B4F),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'SalatMiqat',
                      style: TextStyle(
                        color: Colors.black87,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Prayer times & qibla companion',
                      style: TextStyle(color: Colors.black54, fontSize: 13),
                    ),
                  ],
                ),
              ),
              ListTile(
                leading: const Icon(Icons.home_outlined),
                title: const Text('Home'),
                onTap: () => Navigator.pop(context),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text(
                  'Unsubscribe',
                  style: TextStyle(color: Colors.red),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _unsubscribe();
                },
              ),
            ],
          ),
        ),
      ),
      body: RefreshIndicator(
        color: AppColors.accent,
        backgroundColor: AppColors.surface,
        onRefresh: () async {
          final loc = _location;
          if (loc != null) {
            await _loadTimings(loc);
          } else {
            await _bootstrap();
          }
        },
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _buildHeader()),
            if (_loading && _today == null)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.accent),
                ),
              )
            else if (_error != null && _today == null)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _ErrorBlock(message: _error!, onRetry: _bootstrap),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                sliver: SliverList(
                  delegate: SliverChildListDelegate.fixed([
                    _NamazetCard(today: _today!),
                    const SizedBox(height: 16),
                    _NisfiddoCard(today: _today!),
                    const SizedBox(height: 16),
                    _SahariIftarCard(today: _today!, tomorrow: _tomorrow),
                  ]),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final t = Theme.of(context).textTheme;
    final loc = _location;
    final locText = loc == null
        ? 'Locating…'
        : (loc.displayLabel ?? '${loc.upazila}, ${loc.district}');
    final coords = loc == null
        ? null
        : '${loc.latitude.toStringAsFixed(3)}, ${loc.longitude.toStringAsFixed(3)}';

    return Container(
      decoration: const BoxDecoration(gradient: AppColors.headerGradient),
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.of(context).padding.top + 18,
        20,
        28,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                ),
                child: const Icon(
                  Icons.nightlight_round,
                  color: AppColors.accent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('SALAT MIQAT', style: t.labelLarge),
                    const SizedBox(height: 2),
                    Text(_todayLabel(), style: t.titleLarge),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Use GPS',
                onPressed: _useGps,
                icon: const Icon(Icons.my_location, color: AppColors.accent),
              ),
            ],
          ),
          const SizedBox(height: 22),
          GestureDetector(
            onTap: _pickLocation,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 15,
                vertical: 14,
              ),
              decoration: BoxDecoration(
                color: AppColors.surfaceAlt.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(AppRadii.md),
                border: Border.all(color: AppColors.divider),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.place_outlined,
                    color: AppColors.accent,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          locText,
                          style: t.titleLarge,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (coords != null) ...[
                          const SizedBox(height: 2),
                          Text(coords, style: t.bodySmall),
                        ],
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.expand_more,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NamazetCard extends StatelessWidget {
  final PrayerTimings today;
  const _NamazetCard({required this.today});
  @override
  Widget build(BuildContext context) {
    return SectionCard(
      icon: Icons.mosque_outlined,
      title: 'নামাজের সময়',
      accent: AppColors.accent,
      rows: [
        TimeRow(
          label: 'ফজর',
          startTime: _to12h(today.fajr),
          endTime: _to12h(today.sunrise),
          icon: Icons.wb_twilight,
          color: AppColors.accent,
        ),
        TimeRow(
          label: 'যোহর',
          startTime: _to12h(today.dhuhr),
          endTime: _to12h(today.asr),
          icon: Icons.wb_sunny_outlined,
          color: AppColors.accent,
        ),
        TimeRow(
          label: 'আসর',
          startTime: _to12h(today.asr),
          endTime: _to12h(today.maghrib),
          icon: Icons.sunny_snowing,
          color: AppColors.accent,
        ),
        TimeRow(
          label: 'মাগরিব',
          startTime: _to12h(today.maghrib),
          endTime: _to12h(today.isha),
          icon: Icons.water_drop_outlined,
          color: AppColors.accent,
        ),
        TimeRow(
          label: 'ইশা',
          startTime: _to12h(today.isha),
          icon: Icons.bedtime_outlined,
          color: AppColors.accent,
        ),
      ],
    );
  }
}

class _NisfiddoCard extends StatelessWidget {
  final PrayerTimings today;
  const _NisfiddoCard({required this.today});
  @override
  Widget build(BuildContext context) {
    return SectionCard(
      icon: Icons.timer_outlined,
      title: 'নিষিদ্ধ সময়',
      accent: AppColors.danger,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      rows: [
        _NisfiddoRow(
          label: 'সূর্যোদয়',
          hint: 'সকাল',
          startTime: _to12h(today.sunrise),
          endTime: _to12h(_addMinutes(today.sunrise, 15)),
          icon: Icons.wb_twilight,
        ),
        _NisfiddoRow(
          label: 'মধ্যাহ্ন',
          hint: 'দুপুর',
          startTime: _to12h(_addMinutes(today.dhuhr, -4)),
          endTime: _to12h(_addMinutes(today.dhuhr, 8)),
          icon: Icons.wb_sunny_outlined,
        ),
        _NisfiddoRow(
          label: 'সূর্যস্ত',
          hint: 'সন্ধ্যা',
          startTime: _to12h(_addMinutes(today.asr, 30)),
          endTime: _to12h(today.maghrib),
          icon: Icons.nights_stay_outlined,
        ),
      ],
    );
  }
}

class _NisfiddoRow extends StatelessWidget {
  final String label;
  final String hint;
  final String startTime;
  final String endTime;
  final IconData icon;

  const _NisfiddoRow({
    required this.label,
    required this.hint,
    required this.startTime,
    required this.endTime,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: AppColors.danger.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(AppRadii.xs),
          ),
          child: Icon(icon, size: 16, color: AppColors.danger),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            '$label ($hint)',
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w400,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Text(
          '$startTime  -  $endTime',
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 15,
            fontWeight: FontWeight.w400,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _SahariIftarCard extends StatelessWidget {
  final PrayerTimings today;
  final PrayerTimings? tomorrow;
  const _SahariIftarCard({required this.today, this.tomorrow});
  @override
  Widget build(BuildContext context) {
    final tomorrowFajr = tomorrow?.fajr ?? today.fajr;
    return SectionCard(
      icon: Icons.restaurant_outlined,

      title: 'সেহরি ও ইফতার',
      accent: AppColors.success,
      rows: [
        TimeRow(
          label: 'আজকের সেহরি',
          startTime: _to12h(today.fajr),
          icon: Icons.bakery_dining_outlined,
          color: AppColors.success,
        ),
        TimeRow(
          label: 'আজকের ইফতার',
          startTime: _to12h(today.maghrib),
          icon: Icons.local_dining_outlined,
          color: AppColors.success,
        ),
        TimeRow(
          label: 'কালকের সেহরি',
          startTime: _to12h(tomorrowFajr),
          icon: Icons.bakery_dining_outlined,
          color: AppColors.success,
        ),
      ],
    );
  }
}

class _ErrorBlock extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorBlock({required this.message, required this.onRetry});
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.cloud_off_outlined, color: AppColors.danger, size: 48),
          const SizedBox(height: 14),
          Text(
            'Could not load timings',
            style: t.headlineMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(message, style: t.bodySmall, textAlign: TextAlign.center),
          const SizedBox(height: 18),
          ElevatedButton(
            onPressed: onRetry,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: const Color(0xFF1A1306),
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadii.md),
              ),
            ),
            child: const Text(
              'Try Again',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

/// Returns time string adjusted by minutes. Returns the source on parse fail.
String _addMinutes(String hhmm, int minutes) {
  try {
    final parts = hhmm.split(':');
    if (parts.length < 2) return hhmm;
    final h = int.parse(parts[0]);
    final m = int.parse(parts[1]);
    final t = DateTime(2000, 1, 1, h, m).add(Duration(minutes: minutes));
    return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
  } catch (_) {
    return hhmm;
  }
}

/// Convert 24-hour "HH:mm" to 12-hour "hh:mm AM/PM".
String _to12h(String hhmm) {
  try {
    final parts = hhmm.split(':');
    if (parts.length < 2) return hhmm;
    var h = int.parse(parts[0]);
    final m = int.parse(parts[1]);
    final suffix = h >= 12 ? 'PM' : 'AM';
    h = h % 12;
    if (h == 0) h = 12;
    return '$h:${m.toString().padLeft(2, '0')} $suffix';
  } catch (_) {
    return hhmm;
  }
}