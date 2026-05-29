import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/scan_result_model.dart';
import 'quality_badge.dart';

class ScanTile extends StatelessWidget {
  const ScanTile({super.key, required this.scan});

  final ScanResultModel scan;

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('MMM d, HH:mm').format(scan.createdAt);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => context.push('/result?id=${scan.id}'),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 64,
                  height: 64,
                  child: File(scan.imagePath).existsSync()
                      ? Image.file(File(scan.imagePath), fit: BoxFit.cover)
                      : ColoredBox(
                          color: AppColors.wheatGold,
                          child: Icon(Icons.grain, color: AppColors.earthBrown),
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      scan.grainName,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      '${scan.confidence.toStringAsFixed(0)}% • $dateStr',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              QualityBadge(grade: scan.qualityGrade),
            ],
          ),
        ),
      ),
    );
  }
}
