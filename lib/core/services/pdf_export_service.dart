import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import '../../models/profile_model.dart';
import '../../models/medication_model.dart';
import '../constants/clinical_constants.dart';

class PdfExportService {
  static final PdfExportService instance = PdfExportService._init();
  PdfExportService._init();

  Future<void> generateAndShareClinicalReport({
    required ProfileModel profile,
    required List<MedicationModel> medications,
    String langCode = 'en',
  }) async {
    final pdf = pw.Document();
    final nowStr = DateTime.now().toString().substring(0, 16);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (pw.Context context) {
          return [
            // Pengepala Laporan Klinikal
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'MEDPASS • CLINICAL MEDICATION PASSPORT',
                      style: pw.TextStyle(
                          fontSize: 16,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.teal800),
                    ),
                    pw.Text(
                      'User-Reported Medication Summary for Care / Pharmacy Review',
                      style: const pw.TextStyle(
                          fontSize: 9, color: PdfColors.grey700),
                    ),
                  ],
                ),
                pw.Text('Generated: $nowStr',
                    style: const pw.TextStyle(fontSize: 9)),
              ],
            ),
            pw.Divider(thickness: 1.5, color: PdfColors.teal800),
            pw.SizedBox(height: 8),

            // Kotak Amaran Alahan Ubat (Allergy Alert)
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                color:
                    (profile.allergies != null && profile.allergies!.isNotEmpty)
                        ? PdfColors.red50
                        : PdfColors.grey100,
                border: pw.Border.all(
                  color: (profile.allergies != null &&
                          profile.allergies!.isNotEmpty)
                      ? PdfColors.red800
                      : PdfColors.grey400,
                  width: 1.5,
                ),
              ),
              child: pw.Text(
                (profile.allergies != null && profile.allergies!.isNotEmpty)
                    ? 'ALLERGIES ALERT: ${profile.allergies!.toUpperCase()}'
                    : 'ALLERGIES: NO KNOWN ALLERGIES ALLERGY (NKDA)',
                style: pw.TextStyle(
                  fontSize: 11,
                  fontWeight: pw.FontWeight.bold,
                  color: (profile.allergies != null &&
                          profile.allergies!.isNotEmpty)
                      ? PdfColors.red900
                      : PdfColors.black,
                ),
              ),
            ),
            pw.SizedBox(height: 12),

            // Maklumat Pesakit
            pw.Text('PATIENT DETAILS',
                style:
                    pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 4),
            pw.Text('Name: ${profile.fullName}',
                style: const pw.TextStyle(fontSize: 10)),
            pw.Text(
              'Age / Gender / Weight: ${profile.calculatedAge ?? "-"} yrs  |  ${profile.gender ?? "-"}  |  ${profile.weightKg ?? "-"} kg',
              style: const pw.TextStyle(fontSize: 10),
            ),
            if (profile.chronicConditions.isNotEmpty)
              pw.Text(
                'Care Conditions: ${profile.chronicConditions.join(", ")}',
                style:
                    pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
              ),
            pw.SizedBox(height: 14),

            // Jadual Ubat Aktif
            pw.Text('ACTIVE MEDICATIONS (${medications.length})',
                style:
                    pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 6),

            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 9,
                  color: PdfColors.white),
              headerDecoration:
                  const pw.BoxDecoration(color: PdfColors.blueGrey800),
              cellStyle: const pw.TextStyle(fontSize: 9),
              cellPadding: const pw.EdgeInsets.all(6),
              headers: [
                'Active Ingredient (Generic)',
                'Brand & Form',
                'Dosage & Frequency',
                'Source / Facility'
              ],
              data: medications.map((med) {
                final freq = ClinicalConstants.getFrequencyText(
                    med.frequencyCode, langCode);
                final meal =
                    ClinicalConstants.getMealText(med.mealRelation, langCode);
                return [
                  med.genericName,
                  '${med.brandName ?? "-"}\n(${med.dosageForm})',
                  '${med.dosageAmount} — $freq\n$meal',
                  med.dispensingAgency ?? 'Self-Recorded',
                ];
              }).toList(),
            ),
          ];
        },
      ),
    );

    final outputDir = await getTemporaryDirectory();
    final cleanName = profile.fullName.replaceAll(RegExp(r'\s+'), '_');
    final file = File('${outputDir.path}/MedPass_Report_$cleanName.pdf');
    await file.writeAsBytes(await pdf.save());

    await Share.shareXFiles(
      [XFile(file.path)],
      subject: 'MedPass Clinical Medication Summary - ${profile.fullName}',
    );
  }
}
