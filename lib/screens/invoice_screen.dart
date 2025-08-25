import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../models/order.dart';

class InvoiceScreen extends StatelessWidget {
  final Order order;

  const InvoiceScreen({Key? key, required this.order}) : super(key: key);

  Future<Uint8List> _generatePdf(PdfPageFormat format) async {
    final arabicFont = await rootBundle.load("assets/fonts/Cairo-VariableFont_slnt,wght.ttf");
    final ttf = pw.Font.ttf(arabicFont);

    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        theme: pw.ThemeData.withFont(base: ttf),
        pageFormat: format,
        build: (pw.Context context) {
          return pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Container(
              padding: const pw.EdgeInsets.all(30),
            child:  pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Center(
                  child: pw.Text(
                    'مطعم ستار  بيتزا' ,
                    style: pw.TextStyle(
                      fontSize: 24,
                      fontWeight: pw.FontWeight.bold,
                      font: ttf,
                    ),
                  ),
                ),
                pw.SizedBox(height: 20),
                pw.Text('معلومات العميل:', style: pw.TextStyle(fontSize: 18)),
                pw.Text('الاسم: ${order.customerName}'),
                pw.Text('الهاتف: ${order.phone}'),
                pw.Text('العنوان: ${order.address}'),
                pw.Text('وقت التوصيل: ${order.deliveryTime.toString()}'),
                pw.SizedBox(height: 20),
                pw.Text('المنتجات:', style: pw.TextStyle(fontSize: 18)),
                ...order.items.map((item) => pw.Container(
                  margin: const pw.EdgeInsets.only(top: 10),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(item.name),
                      pw.Text('${item.quantity} × ${item.price} = ${item.totalPrice} ريال'),
                    ],
                  ),
                )),
                pw.Divider(),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('الإجمالي:'),
                    pw.Text('${order.total} ريال'),
                  ],
                ),
              ],
            ),
          ),
          );
        },
      ),
    );

    return pdf.save();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'طباعة الفاتورة',
            style: TextStyle(fontFamily: 'Tajawal'),
          ),
          backgroundColor: Colors.red.shade700,
        ),
        body: Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  secondary: Colors.red,
                ),
          ),
          child: PdfPreview(
               pdfPreviewPageDecoration: BoxDecoration(
            color: Colors.grey[200],
          ),
          pdfFileName: "فاتورة",
          actionBarTheme :  PdfActionBarTheme(
            backgroundColor: Colors.red.shade700,
          ),
                   
            build: _generatePdf,
          ),
        ),
      ),
    );
  }
}