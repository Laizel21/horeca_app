import 'package:flutter/material.dart';
import 'package:horeca_app/screens/loginscreen.dart';
import 'package:horeca_app/screens/profile.dart';
import 'package:horeca_app/screens/notifcations.dart';
import 'package:horeca_app/screens/pages/about.dart';
import 'package:horeca_app/screens/pages/privacypolicy.dart';
import 'package:horeca_app/screens/pages/termsnconditions.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  int _currentIndex = 4; // default selected tab = Account
  final supabase = Supabase.instance.client;
  bool _isLoggingOut = false;

  Future<void> _logout() async {
    setState(() => _isLoggingOut = true);
    try {
      await supabase.auth.signOut();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const Loginscreen()),
        (route) => false,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Logout failed: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoggingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Account",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFFee7402),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const NotificationsPage()),
              );
            },
          ),
        ],
      ),
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            const Text(
              "My Account",
              style: TextStyle(
                color: Colors.black,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            // Profile
            ListTile(
              leading: const Icon(Icons.person, color: Colors.orange),
              title: const Text("Profile"),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfilePage())),
            ),
            const Divider(),

            // Delivery Addresses
            ListTile(
              leading: const Icon(Icons.location_on, color: Colors.green),
              title: const Text("Delivery Addresses"),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
              onTap: () {},
            ),
            const Divider(),

            // Order History
            ListTile(
              leading: const Icon(Icons.receipt_long, color: Colors.orange),
              title: const Text("Order History"),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
              onTap: () {},
            ),
            const Divider(),

            // Privacy Policy
            ListTile(
              leading: const Icon(Icons.privacy_tip_outlined, color: Color(0xFFee7402)),
              title: const Text("Privacy Policy"),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
              onTap: () => Navigator.push(
                context, 
                MaterialPageRoute(builder: (context) => const PrivacyPolicyPage()),
              ),
            ),
            const Divider(),

            // Terms & Conditions
            ListTile(
              leading: const Icon(Icons.description_outlined, color: Color(0xFFee7402)),
              title: const Text("Terms & Conditions"),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
              onTap: () => Navigator.push(
                context, 
                MaterialPageRoute(builder: (context) => const TermsConditionsPage()),
              ),
            ),
            const Divider(),

            // About
            ListTile(
              leading: const Icon(Icons.info_outline, color: Color(0xFFee7402)),
              title: const Text("About"),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
              onTap: () => Navigator.push(
                context, 
                MaterialPageRoute(builder: (context) => const AboutPage()),
              ),
            ),
            const Divider(),

            // Logout
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text("Logout"),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
              onTap: _isLoggingOut ? null : _logout,
            ),
          ],
        ),
      ),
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
