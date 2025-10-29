import 'package:flutter/material.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  // Example placeholder notifications
  final List<Map<String, String>> notifications = const [
    {'title': 'Offer Alert', 'subtitle': 'You have a new KFC deal!'},
    {'title': 'Points Update', 'subtitle': 'You earned 50 points!'},
    {'title': 'Reminder', 'subtitle': 'Your pizza voucher expires tomorrow.'},
    {'title': 'New Reward', 'subtitle': 'Redeem your free coffee now!'},
    {'title': 'Promo', 'subtitle': 'MDS special offer available today.'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Notifications',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
            ),
        ),
        backgroundColor: const Color(0xFFee7402),
        elevation: 0,
        iconTheme: const IconThemeData(
          color: Colors.white,
        ),
      ),
      body: ListView.builder(
        itemCount: notifications.length,
        itemBuilder: (context, index) {
          final notif = notifications[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 2,
            child: ListTile(
              leading: const Icon(Icons.notifications, color: Color(0xFF51ae33)),
              title: Text(
                notif['title']!,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(notif['subtitle']!),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16,
              color: Color(0xFF51ae33),),
              onTap: () {
                // Placeholder action when notification is clicked
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Clicked: ${notif['title']}')),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
