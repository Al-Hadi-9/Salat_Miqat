import 'package:flutter/material.dart';

import '../app_theme.dart';

/// A single base "card" widget. The three card types on the home screen
/// (Namazet card, Nisfiddo card, Sahari/Iftar card) are all rendered
/// through this widget — no duplicate paint/layout code.
class SectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color accent;
  final List<Widget> rows;
  final EdgeInsets padding;

  const SectionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.accent,
    required this.rows,
    this.padding = const EdgeInsets.fromLTRB(20, 22, 20, 22),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: AppColors.divider, width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header — icon and title sit side by side, centred vertically.
            Container(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [accent.withValues(alpha: 0.18), Colors.transparent],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Row(
                children: [
                  Icon(icon, color: accent, size: 24),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, thickness: 1, color: AppColors.divider),
            // Rows
            Padding(
              padding: padding,
              child: Column(
                children: [
                  for (var i = 0; i < rows.length; i++) ...[
                    rows[i],
                    if (i != rows.length - 1) ...[
                      const SizedBox(height: 12),
                      Container(
                        height: 1,
                        margin: const EdgeInsets.symmetric(vertical: 0),
                        color: AppColors.divider.withValues(alpha: 0.6),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One prayer/time row inside a SectionCard.
class TimeRow extends StatelessWidget {
  final String label;
  final String startTime;
  final String? endTime;
  final IconData icon;
  final Color color;

  const TimeRow({
    super.key,
    required this.label,
    required this.startTime,
    this.endTime,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final display = endTime == null
        ? startTime
        : '$startTime  →  $endTime';
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(AppRadii.xs),
          ),
          child: Icon(icon, size: 14, color: color),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w400,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Text(
          display,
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