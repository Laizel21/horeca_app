import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class LoyaltyTrackerPage extends StatelessWidget {
  const LoyaltyTrackerPage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> transactions = [
      {
        "date": DateTime(2025, 10, 10),
        "store": "McDonald's",
        "logo": "assets/logos/Mcds.png",
        "amount": 45.00,
        "earned": 45,
        "burned": 0,
        "remaining": 120,
      },
      {
        "date": DateTime(2025, 10, 12),
        "store": "KFC",
        "logo": "assets/logos/kfc.png",
        "amount": 30.00,
        "earned": 30,
        "burned": 0,
        "remaining": 150,
      },
      {
        "date": DateTime(2025, 10, 13),
        "store": "Hardee’s",
        "logo": "assets/logos/Hardees.jpg",
        "amount": 25.00,
        "earned": 25,
        "burned": 0,
        "remaining": 175,
      },
      {
        "date": DateTime(2025, 10, 15),
        "store": "Pizza Hut",
        "logo": "assets/logos/PIZZA.png",
        "amount": 40.00,
        "earned": 0,
        "burned": 20,
        "remaining": 155,
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Points Statement",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFFee7402),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Header Row
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF6F6F6),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: const [
                  Expanded(flex: 3, child: Text("Date", style: TextStyle(fontWeight: FontWeight.bold))),
                  Expanded(flex: 3, child: Text("Store", style: TextStyle(fontWeight: FontWeight.bold))),
                  Expanded(flex: 3, child: Text("Amount", style: TextStyle(fontWeight: FontWeight.bold))),
                  Expanded(flex: 3, child: Text("Points", style: TextStyle(fontWeight: FontWeight.bold))),
                  Expanded(flex: 3, child: Text("Balance", style: TextStyle(fontWeight: FontWeight.bold))),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Data Rows
            Expanded(
              child: ListView.builder(
                itemCount: transactions.length,
                itemBuilder: (context, index) {
                  final txn = transactions[index];
                  final dateStr = DateFormat('dd/MM/yy').format(txn['date']);

                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 3,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        // Date
                        Expanded(
                          flex: 3,
                          child: Text(
                            dateStr,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),

                        // Store Logo
                        Expanded(
                          flex: 2,
                          child: Center(
                            child: CircleAvatar(
                              radius: 20,
                              backgroundColor: Colors.white,
                              backgroundImage: AssetImage(txn['logo']),
                              onBackgroundImageError: (_, __) {},
                            ),
                          ),
                        ),

                        // Amount
                        Expanded(
                          flex: 3,
                          child: Text(
                            "AED ${txn['amount'].toStringAsFixed(2)}",
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),

                        // Points section
                        Expanded(
                          flex: 3,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (txn['earned'] > 0)
                                Text(
                                  "+${txn['earned']} earned",
                                  style: const TextStyle(color: Colors.green, fontSize: 13),
                                ),
                              if (txn['burned'] > 0)
                                Text(
                                  "-${txn['burned']} burned",
                                  style: const TextStyle(color: Colors.red, fontSize: 13),
                                ),
                            ],
                          ),
                        ),
                        // Balance
                        Expanded(
                          flex: 2,
                              child: Text(
                                "${txn['remaining']} left",
                                style: const TextStyle(color: Colors.grey, fontSize: 12),
                              ),
                            
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
