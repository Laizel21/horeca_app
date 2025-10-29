import 'package:flutter/material.dart';
import 'package:horeca_app/screens/accountpage.dart';
import 'package:horeca_app/screens/homepage.dart';
import 'package:horeca_app/screens/offerspage.dart';
import 'package:horeca_app/screens/cartpage.dart';
import 'package:horeca_app/screens/loyalty_offers.dart';

class MainTabView extends StatefulWidget {
  final int initialIndex;
  const MainTabView({super.key, this.initialIndex = 1}); // default Home tab

  @override
  State<MainTabView> createState() => _MainTabViewState();
}

class _MainTabViewState extends State<MainTabView> {
  late int _selectedIndex;
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;

    _pages = [
      const OffersPage(), // Promos
      const Homepage(),   // Home
      const LoyaltyPage(), //
      CartPage(
        cartItems: const [],
        onRemove: (_) {},
      ),
      const LoyaltyPage(),
      const AccountPage(),
    ];
  }

  void _onTabSelected(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        selectedItemColor: const Color(0xFF51ae33),
        unselectedItemColor: Colors.grey,
        onTap: _onTabSelected,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.local_offer), label: "Promos"),
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.stars), label: "Loyalty"),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: "Cart"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Account"),
        ],
      ),
    );
  }
}
