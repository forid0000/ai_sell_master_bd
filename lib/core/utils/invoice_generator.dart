import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class InvoiceGenerator {
  static Future<void> generateAndPrint() async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Sell Master BD', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
                  pw.Text('INVOICE #1001', style: pw.TextStyle(fontSize: 18, color: PdfColors.grey)),
                ],
              ),
              pw.SizedBox(height: 40),
              pw.Text('Bill To:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Text('Rahim Uddin'),
              pw.Text('017XXXXXXXX'),
              pw.Text('Dhanmondi, Dhaka'),
              pw.SizedBox(height: 30),
              pw.TableHelper.fromTextArray(
                context: context,
                data: <List<String>>[
                  <String>['Product', 'Qty', 'Price', 'Total'],
                  <String>['Premium Shirt', '2', '600', '1200'],
                  <String>['Delivery', '1', '60', '60'],
                ],
              ),
              pw.SizedBox(height: 20),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.end,
                children: [
                  pw.Text('Total Amount: ', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
                  pw.Text('1260 BDT', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: PdfColors.blue)),
                ],
              ),
              pw.SizedBox(height: 50),
              pw.Center(child: pw.Text('Thank you for your business!')),
              pw.SizedBox(height: 10),
              pw.Center(
                child: pw.BarcodeWidget(
                  barcode: pw.Barcode.code128(),
                  data: 'SM-1001',
                  width: 200,
                  height: 50,
                ),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }
}
