import 'package:flutter/material.dart';

class LoyaltyOffersPage extends StatefulWidget {
  const LoyaltyOffersPage({super.key});

  @override
  State<LoyaltyOffersPage> createState() => _LoyaltyOffersPageState();
}

class _LoyaltyOffersPageState extends State<LoyaltyOffersPage> {
  // Images and names for the offers
  final List<Map<String, String>> offers = [
    {'image': 'assets/loyalty/kfc.png', 'name': 'KFC Deal'},
    {'image': 'assets/loyalty/mds.jpg', 'name': 'MDS Offer'},
    {'image': 'assets/loyalty/pasta.jpg', 'name': 'Pasta Delight'},
    {'image': 'assets/loyalty/pizza.png', 'name': 'Pizza Treat'},
    {'image': 'assets/loyalty/kfc.png', 'name': 'KFC Deal'},
    {'image': 'assets/loyalty/mds.jpg', 'name': 'MDS Offer'},
    {'image': 'assets/loyalty/pasta.jpg', 'name': 'Pasta Delight'},
    {'image': 'assets/loyalty/pizza.png', 'name': 'Pizza Treat'},
    {'image': 'assets/loyalty/kfc.png', 'name': 'KFC Deal'},
    {'image': 'assets/loyalty/mds.jpg', 'name': 'MDS Offer'},
    // You can add more offers here
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Loyalty Offers",
          style: TextStyle(
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFFee7402),
        elevation: 0,
        iconTheme: const IconThemeData(
          color: Colors.white,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.builder(
          itemCount: offers.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1, // Perfect squares
          ),
          itemBuilder: (context, index) {
            final offer = offers[index];
            return GestureDetector(
              onTap: () {
                // Navigate to detailed offer page or perform action
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Clicked ${offer['name']}')),
                );
              },
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Image
                    Image.asset(
                      offer['image']!,
                      fit: BoxFit.cover,
                    ),
                    // Dark gradient overlay for text readability
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            // ignore: deprecated_member_use
                            Colors.black.withOpacity(0.4),
                            Colors.transparent
                          ],
                          begin: Alignment.bottomCenter,
                          end: Alignment.center,
                        ),
                      ),
                    ),
                    // Text at the bottom
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          offer['name']!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
