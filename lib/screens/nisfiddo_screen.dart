import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../models/prayer_models.dart';

/// "নামাজে পড়ার নিষিদ্ধ সময়" — the three forbidden prayer-time windows.
/// Matches the screenshot: green header, red-accent title bar, three
/// rounded rows, each with a prohibition icon, Bengali + parenthetical label,
/// and a red start → end time range.
class NisfiddoScreen extends StatelessWidget {
  final PrayerTimings today;
  const NisfiddoScreen({super.key, required this.today});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Header(today: today),
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Container(
                    width: 4,
                    height: 22,
                    decoration: BoxDecoration(
                      color: AppColors.danger,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'নামাজে পড়ার নিষিদ্ধ সময়',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                children: [
                  _NisfiddoRow(
                    label: 'সূর্যোদয়',
                    hint: 'সকাল',
                    startTime: today.sunrise,
                    endTime: _addMinutes(today.sunrise, 15),
                  ),
                  const SizedBox(height: 14),
                  _NisfiddoRow(
                    label: 'মধ্যাহ্ন',
                    hint: 'দুপুর',
                    startTime: _addMinutes(today.dhuhr, -4),
                    endTime: _addMinutes(today.dhuhr, 8),
                  ),
                  const SizedBox(height: 14),
                  _NisfiddoRow(
                    label: 'সূর্যস্ত',
                    hint: 'সন্ধ্যা',
                    startTime: _addMinutes(today.asr, 30),
                    endTime: today.maghrib,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final PrayerTimings today;
  const _Header({required this.today});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.headerGradient),
      padding: const EdgeInsets.fromLTRB(8, 10, 8, 18),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          ),
          Expanded(
            child: Text(
              '',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            onPressed: () {/* refresh */},
            icon: const Icon(Icons.refresh, color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }
}

class _NisfiddoRow extends StatelessWidget {
  final String label;
  final String hint;
  final String startTime;
  final String endTime;

  const _NisfiddoRow({
    required this.label,
    required this.hint,
    required this.startTime,
    required this.endTime,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: AppColors.divider),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.danger.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(AppRadii.sm),
            ),
            child: const Icon(
              Icons.block,
              color: AppColors.danger,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$label ($hint)',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$startTime - $endTime',
                  style: const TextStyle(
                    color: AppColors.danger,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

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
