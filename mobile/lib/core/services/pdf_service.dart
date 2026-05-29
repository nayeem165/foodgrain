import 'dart:io';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../data/models/scan_result_model.dart';

/// Export scan results as PDF reports.
class PdfService {
  Future<void> exportScanReport(ScanResultModel scan) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Text(
              'GrainVision AI — Scan Report',
              style: pw.TextStyle(
                fontSize: 22,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
          pw.SizedBox(height: 16),
          _row('Grain', scan.grainName),
          _row('Scientific Name', scan.scientificName),
          _row('Category', scan.category),
          _row('Confidence', '${scan.confidence.toStringAsFixed(1)}%'),
          _row('Quality Grade', scan.qualityGrade),
          _row('Quality Score', scan.qualityScore.toStringAsFixed(1)),
          _row('Disease', scan.diseaseDetected ? scan.diseaseName : 'None'),
          _row('Damaged %', '${scan.damagedPercent.toStringAsFixed(1)}%'),
          _row('Grain Count', '${scan.grainCount}'),
          _row('Moisture Est.', '${scan.moisturePrediction.toStringAsFixed(1)}%'),
          if (scan.marketPricePerKg != null)
            _row('Market Price', '₹${scan.marketPricePerKg}/kg'),
          pw.SizedBox(height: 20),
          pw.Text('Recommendations',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          ...scan.recommendations.map((r) => pw.Bullet(text: r)),
          pw.SizedBox(height: 20),
          pw.Text(
            'Generated: ${scan.createdAt}',
            style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey),
          ),
        ],
      ),
    );

    await Printing.layoutPdf(onLayout: (_) => pdf.save());
  }

  pw.Widget _row(String label, String value) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 8),
        child: pw.Row(
          children: [
            pw.SizedBox(
              width: 140,
              child: pw.Text(label,
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ),
            pw.Expanded(child: pw.Text(value)),
          ],
        ),
      );
}
