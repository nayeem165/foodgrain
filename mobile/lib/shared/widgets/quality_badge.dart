import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class QualityBadge extends StatelessWidget {
  const QualityBadge({super.key, required this.grade});

  final String grade;

  Color get _color {
    switch (grade.toLowerCase()) {
      case 'premium':
        return AppColors.premium;
      case 'medium':
        return AppColors.medium;
      default:
        return AppColors.low;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _color, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.verified, size: 16, color: _color),
          const SizedBox(width: 6),
          Text(
            grade,
            style: TextStyle(
              color: _color,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
