import 'package:flutter/material.dart';

class OffersPage extends StatefulWidget {
  const OffersPage({super.key});

  @override
  State<OffersPage> createState() => _OffersPageState();
}

class _OffersPageState extends State<OffersPage> {
  TextEditingController txtSearch = TextEditingController();
  int _currentIndex = 1; // Offer tab selected

  final List<Map<String, String>> offers = [
    {"name": "10% off pizza", "image": "assets/offers/pizzahut.jpg"},
    {"name": "Free dessert 50 DHS order", "image": "assets/offers/freedessert.jpg"},
    {"name": "Combo meals", "image": "assets/offers/combo.jpg"},
    {"name": "50% off", "image": "assets/offers/Japanese.jpg"},
    {"name": "10% off pizza", "image": "assets/offers/pizzahut.jpg"},
    {"name": "Free dessert with 50 DHS order", "image": "assets/offers/freedessert.jpg"},
    {"name": "Combo meals", "image": "assets/offers/combo.jpg"},
    {"name": "50% off", "image": "assets/offers/Japanese.jpg"}
  ];

  @override
  Widget build(BuildContext context) {
    // ✅ Receive argument (promo name) from previous page
    final args = ModalRoute.of(context)!.settings.arguments as Map?;
    final selectedPromo = args?['selectedPromo'];

    // ✅ Copy original offers
    List<Map<String, String>> sortedOffers = List.from(offers);

    // ✅ Move only the first occurrence of selected promo to the top
    if (selectedPromo != null) {
      final firstIdx = sortedOffers.indexWhere((e) => e['name'] == selectedPromo);
      if (firstIdx > 0) {
        final item = sortedOffers.removeAt(firstIdx);
        sortedOffers.insert(0, item);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Promos",
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFFee7402),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            const Text(
              "Latest Promos",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: sortedOffers.length,
                itemBuilder: (context, index) {
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(12),
                            bottomLeft: Radius.circular(12),
                          ),
                          child: Image.asset(
                            sortedOffers[index]['image']!,
                            height: 100,
                            width: 120,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.local_offer, size: 60, color: Colors.grey),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            sortedOffers[index]['name']!,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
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

      // ✅ Bottom Navigation Bar
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: const Color(0xFF51ae33),
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });

          if (index == 0) {
            Navigator.pushNamed(context, '/home');
          } else if (index == 1) {
            Navigator.pushNamed(context, '/Promos');
          } else if (index == 2) {
            Navigator.pushNamed(context, '/loyalty');
          } else if (index == 3) {
            Navigator.pushNamed(context, '/cart');
          } else if (index == 4) {
            Navigator.pushNamed(context, '/account');
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.local_offer), label: "Promos"),
          BottomNavigationBarItem(icon: Icon(Icons.star), label: "Loyalty"),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: "Cart"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Account"),
        ],
      ),
    );
  }
}
