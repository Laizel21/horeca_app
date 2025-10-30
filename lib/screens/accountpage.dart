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
    // Screen size references
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;

    // Scale values for responsiveness
    double fontScale(double base) => base * (width / 390); // 390 = iPhone 12 width baseline
    double spacing(double base) => base * (height / 844); // 844 = iPhone 12 height baseline

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Account",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: fontScale(18),
          ),
        ),
        backgroundColor: const Color(0xFFee7402),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none, color: Colors.white),
            iconSize: fontScale(24),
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
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(spacing(20)),
          child: ListView(
            children: [
              Text(
                "My Account",
                style: TextStyle(
                  color: Colors.black,
                  fontSize: fontScale(22),
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: spacing(20)),

              // Profile
              _buildListTile(
                icon: Icons.person,
                iconColor: Colors.orange,
                title: "Profile",
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (context) => const ProfilePage())),
              ),
              const Divider(),

              // Delivery Addresses
              _buildListTile(
                icon: Icons.location_on,
                iconColor: Colors.green,
                title: "Delivery Addresses",
                onTap: () {},
              ),
              const Divider(),

              // Order History
              _buildListTile(
                icon: Icons.receipt_long,
                iconColor: Colors.orange,
                title: "Order History",
                onTap: () {},
              ),
              const Divider(),

              // Privacy Policy
              _buildListTile(
                icon: Icons.privacy_tip_outlined,
                iconColor: const Color(0xFFee7402),
                title: "Privacy Policy",
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const PrivacyPolicyPage()),
                ),
              ),
              const Divider(),

              // Terms & Conditions
              _buildListTile(
                icon: Icons.description_outlined,
                iconColor: const Color(0xFFee7402),
                title: "Terms & Conditions",
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const TermsConditionsPage()),
                ),
              ),
              const Divider(),

              // About
              _buildListTile(
                icon: Icons.info_outline,
                iconColor: const Color(0xFFee7402),
                title: "About",
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AboutPage()),
                ),
              ),
              const Divider(),

              // Logout
              _buildListTile(
                icon: Icons.logout,
                iconColor: Colors.red,
                title: "Logout",
                onTap: _isLoggingOut ? null : _logout,
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: const Color(0xFF51ae33),
        unselectedItemColor: const Color(0xFFc1bbb4),
        type: BottomNavigationBarType.fixed,
        selectedFontSize: fontScale(12),
        unselectedFontSize: fontScale(12),
        iconSize: fontScale(24),
        onTap: (index) {
          setState(() => _currentIndex = index);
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

  Widget _buildListTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required VoidCallback? onTap,
  }) {
    final width = MediaQuery.of(context).size.width;
    double fontScale(double base) => base * (width / 390);

    return ListTile(
      leading: Icon(icon, color: iconColor, size: fontScale(24)),
      title: Text(
        title,
        style: TextStyle(fontSize: fontScale(16)),
      ),
      trailing: Icon(Icons.arrow_forward_ios,
          size: fontScale(16), color: Colors.grey),
      onTap: onTap,
      contentPadding: EdgeInsets.symmetric(horizontal: fontScale(4)),
    );
  }
}
