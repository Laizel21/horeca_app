import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Import your screens
import 'package:horeca_app/screens/accountpage.dart';
import 'package:horeca_app/screens/homepage.dart';
import 'package:horeca_app/screens/loyalty_offers.dart';
import 'package:horeca_app/screens/welcome_screen.dart';
import 'package:horeca_app/screens/offerspage.dart';
import 'package:horeca_app/screens/cartpage.dart';
import 'package:horeca_app/themes/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase
  await Supabase.initialize(
    url: 'https://ldwsqkgakvnfiyntwwai.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imxkd3Nxa2dha3ZuZml5bnR3d2FpIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjAyNzg1MDMsImV4cCI6MjA3NTg1NDUwM30.Gn-gAtYi4lkWoc2Mcky6mRHrMTqofvnZ213tsE_8qVk',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Horeca',
          theme: lightMode,
          home: child, // Starts with WelcomeScreen
          routes: {
            '/home': (context) => const Homepage(),
            '/Promos': (context) => const OffersPage(),
            '/cart': (context) =>
                CartPage(cartItems: const [], onRemove: (_) {}),
            '/loyalty': (context) => const LoyaltyPage(),
            '/account': (context) => const AccountPage(),
          },
        );
      },
      child: const WelcomeScreen(),
    );
  }
}
  