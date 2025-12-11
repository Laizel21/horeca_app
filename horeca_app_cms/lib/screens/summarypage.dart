import 'package:flutter/material.dart';

class SummaryPage extends StatelessWidget {
  final List<SelectedItem> selectedItems;
  const SummaryPage({super.key, required this.selectedItems});

  @override
  Widget build(BuildContext context) {
    // Group same items together (item name → count)
    final Map<String, List<SelectedItem>> grouped = {};
    for (var item in selectedItems) {
      grouped.putIfAbsent(item.name, () => []);
      grouped[item.name]!.add(item);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Summary"),
        backgroundColor: Colors.orange,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Invoice Summary",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // Table Header
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              color: Colors.orange.withOpacity(0.2),
              child: Row(
                children: const [
                  Expanded(flex: 3, child: Text("Item Name", style: headerStyle)),
                  Expanded(flex: 1, child: Text("Qty", style: headerStyle)),
                  Expanded(flex: 2, child: Text("Subtotal", style: headerStyle)),
                  Expanded(flex: 2, child: Text("VAT (5%)", style: headerStyle)),
                  Expanded(flex: 2, child: Text("Final Price", style: headerStyle)),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // Table Rows
            ...grouped.entries.map((entry) {
              final name = entry.key;
              final items = entry.value;
              final qty = items.length;
              final pricePerItem = items.first.price;
              final subtotal = qty * pricePerItem;
              final vat = subtotal * 0.05;
              final finalPrice = subtotal + vat;

              return Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: Colors.grey))),
                child: Row(
                  children: [
                    Expanded(flex: 3, child: Text(name, style: rowStyle)),
                    Expanded(flex: 1, child: Text(qty.toString(), style: rowStyle)),
                    Expanded(flex: 2, child: Text("AED ${subtotal.toStringAsFixed(2)}", style: rowStyle)),
                    Expanded(flex: 2, child: Text("AED ${vat.toStringAsFixed(2)}", style: rowStyle)),
                    Expanded(flex: 2, child: Text("AED ${finalPrice.toStringAsFixed(2)}", style: rowStyle)),
                  ],
                ),
              );
            }),

            const SizedBox(height: 20),

            // Grand Total
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                "Grand Total: AED ${calculateGrandTotal(grouped).toStringAsFixed(2)}",
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black),
              ),
            ),
          ],
        ),
      ),
    );
  }

  double calculateGrandTotal(Map<String, List<SelectedItem>> grouped) {
    double total = 0;
    grouped.forEach((_, items) {
      final subtotal = items.length * items.first.price;
      final vat = subtotal * 0.05;
      total += subtotal + vat;
    });
    return total;
  }
}

const TextStyle headerStyle =
    TextStyle(fontSize: 16, fontWeight: FontWeight.bold);

const TextStyle rowStyle = TextStyle(fontSize: 15);

// Class to hold selected items with price
class SelectedItem {
  final String name;
  final double price;

  SelectedItem({required this.name, required this.price});
}
