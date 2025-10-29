import 'package:flutter/material.dart';
import 'loyalty_tracker_page.dart'; // ✅ make sure this path is correct

class LoyaltyPage extends StatefulWidget {
  const LoyaltyPage({super.key});

  @override
  State<LoyaltyPage> createState() => _LoyaltyPageState();
}

class _LoyaltyPageState extends State<LoyaltyPage> {
  int _currentIndex = 2; // Loyalty tab selected by default

  @override
  Widget build(BuildContext context) {
    // Dummy user info and offers
    const String userName = "Laizel";
    const int userPoints = 120;

    final List<Map<String, dynamic>> loyaltyOffers = [
      {
        "title": "Free Burger",
        "points": 100,
        "image": "assets/loyalty/mds.jpg",
        "desc": "Redeem 100 points to get a free burger from McDonald's."
      },
      {
        "title": "Free Pizza Slice",
        "points": 200,
        "image": "assets/loyalty/pizza.png",
        "desc": "Enjoy a delicious pizza slice for 200 points."
      },
      {
        "title": "Dessert on Us",
        "points": 150,
        "image": "assets/loyalty/kfc.png",
        "desc": "Redeem 150 points for a complimentary dessert."
      },
      {
        "title": "Free Pasta Bowl",
        "points": 250,
        "image": "assets/loyalty/pasta.jpg",
        "desc": "Get a creamy pasta bowl for just 250 points."
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Loyalty Offers",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFFee7402),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // 🔸 Top Card
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFc1bbb4),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: const Color(0xFF51ae33), width: 1),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Left text
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: const TextStyle(color: Colors.black, fontSize: 16),
                      children: [
                        TextSpan(
                          text: "Hello $userName,\n",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        const TextSpan(text: "You now have "),
                        TextSpan(
                          text: "$userPoints points",
                          style: const TextStyle(
                            color: Color(0xFF51ae33),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Right button
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const LoyaltyTrackerPage(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.track_changes, size: 18),
                  label: const Text("Points Statement"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF51ae33),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                  ),
                ),
              ],
            ),
          ),

          // 🔹 Loyalty offers list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: loyaltyOffers.length,
              itemBuilder: (context, index) {
                final offer = loyaltyOffers[index];
                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  elevation: 3,
                  margin: const EdgeInsets.only(bottom: 16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(15),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                              "You selected ${offer['title']} (${offer['points']} pts)"),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(15),
                            bottomLeft: Radius.circular(15),
                          ),
                          child: Image.asset(
                            offer['image'],
                            height: 100,
                            width: 100,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.card_giftcard,
                                    color: Color(0xFFee7402), size: 60),
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  offer['title'],
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  offer['desc'],
                                  style:
                                      const TextStyle(color: Colors.black54),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(Icons.star,
                                        color: Color(0xFFee7402), size: 18),
                                    const SizedBox(width: 4),
                                    Text(
                                      "${offer['points']} pts",
                                      style: const TextStyle(
                                        color: Color(0xFFee7402),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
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
        ],
      ),

      // ✅ Fixed Bottom Navigation Bar
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: const Color(0xFF51ae33),
        unselectedItemColor: const Color(0xFFc1bbb4),
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });

          if (index == 0) {
            Navigator.pushNamed(context, '/home');
          } else if (index == 1) {
            Navigator.pushNamed(context, '/Promos');
          } else if (index == 2) {
            Navigator.pushNamed(context,'/loyalty');
          } else if (index == 3) {
            Navigator.pushNamed(context, '/cart');
          } else if (index == 4) {
            Navigator.pushNamed(context, '/account');
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(
              icon: Icon(Icons.local_offer), label: "Promos"),
          BottomNavigationBarItem(icon: Icon(Icons.star), label: "Loyalty"),
          BottomNavigationBarItem(
              icon: Icon(Icons.shopping_cart), label: "Cart"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Account"),
        ],
      ),
    );
  }
}
