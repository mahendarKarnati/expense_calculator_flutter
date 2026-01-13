import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/expense.dart';
import '../services/pdf_service.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Box box = Hive.box('expenses');

  double get grandTotal => box.values.fold(
      0, (sum, e) => sum + Expense.fromMap(e).total);

  void addExpense() {
    String name = '';
    int qty = 0;
    double price = 0;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add Expense'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(decoration: const InputDecoration(labelText: 'Name'), onChanged: (v) => name = v),
            TextField(decoration: const InputDecoration(labelText: 'Quantity'), keyboardType: TextInputType.number, onChanged: (v) => qty = int.tryParse(v) ?? 0),
            TextField(decoration: const InputDecoration(labelText: 'Price'), keyboardType: TextInputType.number, onChanged: (v) => price = double.tryParse(v) ?? 0),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              box.add(Expense(name, qty, price).toMap());
              Navigator.pop(context);
              setState(() {});
            },
            child: const Text('SAVE'),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Expense Calculator')),
      floatingActionButton:
          FloatingActionButton(onPressed: addExpense, child: const Icon(Icons.add)),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              children: box.values.map<Widget>((e) {
                final ex = Expense.fromMap(e);
                return ListTile(
                  title: Text(ex.name),
                  subtitle: Text('${ex.quantity} × ${ex.price}'),
                  trailing: Text(ex.total.toStringAsFixed(2)),
                );
              }).toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Text('Grand Total: ₹${grandTotal.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ElevatedButton(
                  onPressed: () => PdfService.generatePdf(box.values.toList()),
                  child: const Text('Generate PDF'),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
