import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class PdfGenerator {
  static String? _cachedTempPath;

  static Future<void> generateResultPdf({
    required String title,
    required String studentName,
    required String studentUSN,
    required String studentCourse,
    required String studentSemester,
    required String studentDepartment,
    required String resultValue,
    required List<Map<String, String>> data,
    required bool isSGPA,
    String? percentage,
  }) async {
    final pdf = pw.Document(compress: true);

    pdf.addPage(
      pw.Page(
        margin: const pw.EdgeInsets.all(40),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Text('EngiNotes Academic Portal', 
                      style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
                    pw.Text('OFFICIAL STATEMENT OF MARKS', 
                      style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.grey700)),
                    pw.SizedBox(height: 10),
                    pw.Divider(thickness: 2, color: PdfColors.blue900),
                  ]
                )
              ),
              pw.SizedBox(height: 20),

              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey400),
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5)),
                ),
                child: pw.Column(
                  children: [
                    _buildDetailRow('Name of Student:', studentName.toUpperCase()),
                    _buildDetailRow('USN:', studentUSN.toUpperCase()),
                    _buildDetailRow('Course/Branch:', studentCourse.toUpperCase()),
                    pw.Row(
                      children: [
                        pw.Expanded(child: _buildDetailRow('Semester:', studentSemester.toUpperCase())),
                        pw.Expanded(child: _buildDetailRow('Department:', studentDepartment.toUpperCase())),
                      ],
                    ),
                    _buildDetailRow('Academic Report:', title),
                    _buildDetailRow('Generation Date:', '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}'),
                  ]
                )
              ),
              pw.SizedBox(height: 30),

              pw.Text('ACADEMIC PERFORMANCE DETAILS', 
                style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
              pw.SizedBox(height: 10),
              pw.TableHelper.fromTextArray(
                headers: isSGPA ? ['SL NO', 'SUBJECT NAME', 'MARKS', 'GRADE', 'GP', 'CREDITS'] : ['SL NO', 'SEMESTER', 'SGPA', 'CREDITS'],
                data: data.asMap().entries.map((entry) {
                  int index = entry.key + 1;
                  var item = entry.value;
                  if (isSGPA) {
                    return [
                      index.toString(),
                      item['subject'] ?? '',
                      item['marks'] ?? '0',
                      item['grade'] ?? 'F',
                      item['gp'] ?? '0',
                      item['credits'] ?? '0',
                    ];
                  } else {
                    return [
                      index.toString(),
                      item['semester'] ?? '',
                      item['sgpa'] ?? '0.00',
                      item['credits'] ?? '0',
                    ];
                  }
                }).toList(),
                headerStyle: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold, fontSize: 10),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.blue900),
                cellStyle: pw.TextStyle(fontSize: 10),
                cellAlignment: pw.Alignment.center,
                border: pw.TableBorder.all(color: PdfColors.grey400),
              ),

              pw.SizedBox(height: 30),

              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.end,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Container(
                        width: 200,
                        padding: const pw.EdgeInsets.all(12),
                        decoration: pw.BoxDecoration(
                          color: PdfColors.blue50,
                          border: pw.Border.all(color: PdfColors.blue900),
                          borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5)),
                        ),
                        child: pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text(isSGPA ? 'FINAL SGPA:' : 'FINAL CGPA:', 
                              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
                            pw.Text(resultValue, 
                              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
                          ],
                        ),
                      ),
                      if (!isSGPA && percentage != null) ...[
                        pw.SizedBox(height: 8),
                        pw.Container(
                          width: 200,
                          padding: const pw.EdgeInsets.all(8),
                          decoration: pw.BoxDecoration(
                            color: PdfColors.green50,
                            border: pw.Border.all(color: PdfColors.green900),
                            borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5)),
                          ),
                          child: pw.Row(
                            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                            children: [
                              pw.Text('VTU PERCENTAGE:', 
                                style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                              pw.Text('$percentage%', 
                                style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: PdfColors.green900)),
                            ],
                          ),
                        ),
                      ]
                    ]
                  ),
                ],
              ),

              pw.Spacer(),
              pw.Divider(color: PdfColors.grey400),
              pw.Center(
                child: pw.Text('This is a computer-generated report and does not require a physical signature.', 
                  style: pw.TextStyle(fontSize: 8, color: PdfColors.grey600, fontStyle: pw.FontStyle.italic)),
              ),
              pw.Center(
                child: pw.Text('© EngiNotes Smart Academic Portal', 
                  style: pw.TextStyle(fontSize: 8, color: PdfColors.grey600)),
              ),
            ],
          );
        },
      ),
    );

    _cachedTempPath ??= (await getTemporaryDirectory()).path;
    final filePath = '$_cachedTempPath/MarksCard_${studentUSN}_${DateTime.now().millisecondsSinceEpoch}.pdf';
    final file = File(filePath);

    final bytes = await pdf.save();
    await file.writeAsBytes(bytes, flush: true);
    
    Share.shareXFiles([XFile(file.path)], text: 'Statement of Marks - $studentName ($studentUSN)');
  }

  static Future<void> generateComparisonPdf({
    required String studentA,
    required String studentB,
    required List<Map<String, dynamic>> results,
    required String overallWinner,
    required String funnyMessage,
  }) async {
    final pdf = pw.Document(compress: true);

    pdf.addPage(
      pw.Page(
        margin: const pw.EdgeInsets.all(40),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Text('EngiNotes Result Battle', 
                      style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: PdfColors.deepPurple900)),
                    pw.Text('THE ULTIMATE ACADEMIC SHOWDOWN', 
                      style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: PdfColors.grey700)),
                    pw.SizedBox(height: 10),
                    pw.Divider(thickness: 2, color: PdfColors.deepPurple900),
                  ]
                )
              ),
              pw.SizedBox(height: 20),

              pw.Container(
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  color: PdfColors.grey100,
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(10)),
                  border: pw.Border.all(color: PdfColors.grey400),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.center,
                  children: [
                    pw.Text(studentA.toUpperCase(), style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.green900)),
                    pw.Padding(
                      padding: const pw.EdgeInsets.only(left: 20, right: 20),
                      child: pw.Text('VS', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.red900, fontSize: 16)),
                    ),
                    pw.Text(studentB.toUpperCase(), style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
                  ],
                ),
              ),
              pw.SizedBox(height: 30),

              pw.Text('BATTLE SCORECARD', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.TableHelper.fromTextArray(
                headers: ['SUBJECT', studentA, studentB, 'WINNER'],
                data: results.map((res) {
                  return [
                    res['subject'],
                    res['markA'].toString(),
                    res['markB'].toString(),
                    res['winner'],
                  ];
                }).toList(),
                headerStyle: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.deepPurple900),
                cellAlignment: pw.Alignment.center,
                border: pw.TableBorder.all(color: PdfColors.grey400),
              ),
              
              pw.SizedBox(height: 40),
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(20),
                decoration: pw.BoxDecoration(
                  color: PdfColors.deepPurple50,
                  border: pw.Border.all(color: PdfColors.deepPurple900, width: 2),
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(10)),
                ),
                child: pw.Column(
                  children: [
                    pw.Text('THE VERDICT', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColors.grey700)),
                    pw.SizedBox(height: 10),
                    pw.Text(overallWinner, style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, color: PdfColors.deepPurple900)),
                    pw.SizedBox(height: 15),
                    pw.Text(funnyMessage, textAlign: pw.TextAlign.center, style: pw.TextStyle(fontStyle: pw.FontStyle.italic, fontSize: 12)),
                  ],
                ),
              ),

              pw.Spacer(),
              pw.Center(
                child: pw.Text('Generated with ❤️ by EngiNotes Battle Engine', 
                  style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600)),
              ),
            ],
          );
        },
      ),
    );

    _cachedTempPath ??= (await getTemporaryDirectory()).path;
    final filePath = '$_cachedTempPath/BattleReport_${DateTime.now().millisecondsSinceEpoch}.pdf';
    final file = File(filePath);

    final bytes = await pdf.save();
    await file.writeAsBytes(bytes, flush: true);
    
    Share.shareXFiles([XFile(file.path)], text: 'Check out who won the Result Battle! 🏆');
  }

  static pw.Widget _buildDetailRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(top: 2, bottom: 2),
      child: pw.Row(
        children: [
          pw.SizedBox(width: 120, child: pw.Text(label, style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold))),
          pw.Expanded(child: pw.Text(value.isEmpty ? 'N/A' : value, style: pw.TextStyle(fontSize: 10))),
        ],
      ),
    );
  }
}
