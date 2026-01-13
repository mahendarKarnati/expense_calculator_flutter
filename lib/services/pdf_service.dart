import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart';
import 'package:printing/printing.dart';
import '../models/expense.dart';

class PdfService {
  static Future<void> generatePdf(List data) async {
    final pdf = Document();
    final expenses = data.map((e) => Expense.fromMap(e)).toList();

    double total = expenses.fold(0, (s, e) => s + e.total);

    pdf.addPage(
      Page(
        build: (_) => Column(
          children: [
            Text('Expense Report', style: TextStyle(fontSize: 22)),
            SizedBox(height: 10),
            ...expenses.map((e) =>
                Text('${e.name} | ${e.quantity} x ${e.price} = ${e.total}')),
            Divider(),
            Text('Grand Total: ₹$total',
                style: TextStyle(fontSize: 18)),
          ],
        ),
      ),
    );

    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/expense_report.pdf');
    await file.writeAsBytes(await pdf.save());

    await Printing.sharePdf(
        bytes: await pdf.save(), filename: 'expense_report.pdf');
  }
}
