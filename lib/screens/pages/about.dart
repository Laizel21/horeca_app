import 'package:flutter/material.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("About Horeca",
        style: TextStyle(
          color: Colors.white,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),),
        backgroundColor: const Color(0xFFee7402),
        elevation: 0,
        iconTheme: const IconThemeData(
          color: Colors.white,

        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              "About Horeca",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 12),
            Text(
              "Horeca is your trusted food delivery and restaurant loyalty app, designed to connect customers "
              "with their favorite local restaurants. Whether you're craving Chinese, Italian, or Indian cuisine, "
              "Horeca makes it easy to order, earn points, and enjoy exclusive offers.",
              style: TextStyle(fontSize: 16, height: 1.6),
            ),
            SizedBox(height: 20),
            Text(
              "Our Mission",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              "To make dining simple, rewarding, and delightful — bringing restaurants closer to their customers "
              "through technology, convenience, and loyalty rewards.",
              style: TextStyle(fontSize: 16, height: 1.6),
            ),
            SizedBox(height: 20),
            Text(
              "What We Offer",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              "• Seamless online food ordering experience\n"
              "• Exclusive restaurant offers and promotions\n"
              "• Loyalty points system for repeat customers\n"
              "• Fast delivery tracking and easy reordering",
              style: TextStyle(fontSize: 16, height: 1.6),
            ),
            SizedBox(height: 20),
            Text(
              "Contact Us",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              "📍 Horeca HQ, Food District, Dubai, UAE\n"
              "📧 Email: support@horecaapp.com\n"
              "📞 Phone: +971 55 123 4567",
              style: TextStyle(fontSize: 16, height: 1.6),
            ),
            SizedBox(height: 30),
            Center(
              child: Text(
                "© 2025 Horeca App. All rights reserved.",
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
