import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../data/bd_locations.dart';
import '../models/prayer_models.dart';

/// Modal bottom sheet that lets the user pick a Bangladesh division,
/// district (zela) and upazela — or fall back to GPS.
class LocationPickerSheet extends StatefulWidget {
  final AppLocation? current;
  const LocationPickerSheet({super.key, this.current});

  static Future<AppLocation?> show(BuildContext context, {AppLocation? current}) {
    return showModalBottomSheet<AppLocation>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => LocationPickerSheet(current: current),
    );
  }

  @override
  State<LocationPickerSheet> createState() => _LocationPickerSheetState();
}

class _LocationPickerSheetState extends State<LocationPickerSheet> {
  String? _division;
  String? _district;

  @override
  void initState() {
    super.initState();
    // Pre-select from current location if it matches a known district.
    final c = widget.current;
    if (c != null) {
      final division = BdLocations.divisionOf(c.district);
      if (division != null) {
        _division = division;
        _district = c.district;
      }
    }
  }

  void _emit({
    required String district,
    required String upazela,
    required double lat,
    required double lng,
  }) {
    Navigator.of(context).pop(
      AppLocation(
        latitude: lat,
        longitude: lng,
        district: district,
        upazila: upazela,
        displayLabel: '$upazela, $district',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final districtOptions = _division == null
        ? const <String>[]
        : BdLocations.districts[_division!]!.map((d) => d.name).toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, controller) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: ListView(
            controller: controller,
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.divider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text('Select Location', style: t.headlineMedium),
              const SizedBox(height: 4),
              Text(
                'Pick your division and district. Or use GPS for accuracy.',
                style: t.bodySmall,
              ),
              const SizedBox(height: 22),
              _SectionLabel('Division (বিভাগ)'),
              _ChoiceRow(
                items: BdLocations.divisions.map((d) => d.name).toList(),
                selected: _division,
                onTap: (v) => setState(() {
                  _division = v;
                  _district = null;
                }),
              ),
              const SizedBox(height: 18),
              _SectionLabel('District (জেলা)'),
              if (_division == null)
                _Placeholder('Choose a division first')
              else
                _ChoiceRow(
                  items: districtOptions,
                  selected: _district,
                  onTap: (v) {
                    // Emit immediately — no upazela step. The district HQ is
                    // used for both district and upazila fields in AppLocation.
                    final rec = BdLocations.districts[_division!]!
                        .firstWhere((d) => d.name == v);
                    _emit(
                      district: rec.name,
                      upazela: rec.name,
                      lat: rec.lat,
                      lng: rec.lng,
                    );
                  },
                ),
              const SizedBox(height: 12),
              Text(
                'Tip: use the GPS button on the home screen for the most accurate timing.',
                style: t.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.labelLarge,
      ),
    );
  }
}

class _ChoiceRow extends StatelessWidget {
  final List<String> items;
  final String? selected;
  final ValueChanged<String> onTap;
  const _ChoiceRow({
    required this.items,
    required this.selected,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final item in items)
          GestureDetector(
            onTap: () => onTap(item),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: selected == item
                    ? AppColors.accent.withValues(alpha: 0.18)
                    : AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadii.md),
                border: Border.all(
                  color: selected == item
                      ? AppColors.accent
                      : AppColors.divider,
                  width: 1,
                ),
              ),
              child: Text(
                item,
                style: TextStyle(
                  color: selected == item
                      ? AppColors.accent
                      : AppColors.textPrimary,
                  fontWeight: selected == item
                      ? FontWeight.w600
                      : FontWeight.w400,
                  fontSize: 14,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Placeholder extends StatelessWidget {
  final String text;
  const _Placeholder(this.text);
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: AppColors.divider),
      ),
      child: Text(text, style: Theme.of(context).textTheme.bodySmall),
    );
  }
}