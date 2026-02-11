import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

Future<void> buatPdfAdmin() async {
  final pdf = pw.Document();

  // Membuat halaman
  pdf.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      build: (pw.Context context) {
        return pw.Center(
          child: pw.Column(
            children: [
              pw.Text('Laporan Admin', style: pw.TextStyle(fontSize: 40)),
              pw.Divider(),
              pw.TableHelper.fromTextArray(
                data: <List<String>>[
                  <String>['ID', 'Nama', 'Status'],
                  <String>['01', 'Budi Santoso', 'Aktif'],
                  <String>['02', 'Siti Aminah', 'Pending'],
                ],
              ),
            ],
          ),
        );
      },
    ),
  );

  // Menampilkan preview atau langsung cetak
  await Printing.layoutPdf(
    onLayout: (PdfPageFormat format) async => pdf.save(),
  );
}