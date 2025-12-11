// ignore_for_file: deprecated_member_use, avoid_print

import 'dart:typed_data';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:horeca_app_cms/screens/summarypage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://ldwsqkgakvnfiyntwwai.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imxkd3Nxa2dha3ZuZml5bnR3d2FpIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjAyNzg1MDMsImV4cCI6MjA3NTg1NDUwM30.Gn-gAtYi4lkWoc2Mcky6mRHrMTqofvnZ213tsE_8qVk',
  );

  runApp(const RightPanelApp());
}

class RightPanelApp extends StatelessWidget {
  const RightPanelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'App Preview Builder',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: Colors.orange,
        colorScheme: ColorScheme.fromSwatch().copyWith(
          primary: Colors.orange,
          secondary: Colors.green,
        ),
      ),
      home: const RightPanelPage(),
    );
  }
}

class RightPanelPage extends StatefulWidget {
  const RightPanelPage({super.key});

  @override
  RightPanelPageState createState() => RightPanelPageState();
}

class RightPanelPageState extends State<RightPanelPage> {
  bool restaurantPlacement = false;
  bool promoPlacement = false;
  bool loyaltyPlacement = false;

  Uint8List? logoBytes;
  File? logoFile;

  List<PromoItem> promos = [];
  int promoIndex = 0;

  List<PromoItem> loyaltyOffers = [];
  int loyaltyIndex = 0;

  double phoneWidth = 320;
  double phoneHeight = 640;

  final ImagePicker _picker = ImagePicker();
  final supabase = Supabase.instance.client;

  // Prices for tickboxes (hidden)
  final double restaurantPrice = 50.0;
  final double promoPrice = 30.0;
  final double loyaltyPrice = 20.0;

  @override
  void initState() {
    super.initState();
    loadRestaurantLogo();
  }

  Future<void> loadRestaurantLogo() async {
    try {
      final fileList = await supabase.storage
          .from('restaurant-assets')
          .list(path: 'restaurant_logos/');

      if (fileList.isEmpty) return;

      fileList.sort((a, b) => b.createdAt!.compareTo(a.createdAt!));
      final latestFile = fileList.first.name;

      final bytes = await supabase.storage
          .from('restaurant-assets')
          .download('restaurant_logos/$latestFile');

      setState(() {
        logoBytes = bytes;
      });
    } catch (e) {
      print("Error loading latest restaurant logo: $e");
    }
  }

  Future<void> pickPromoImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      final bytes = await image.readAsBytes();
      setState(() {
        promos.add(PromoItem(imageFile: File(image.path), imageBytes: bytes));
        promoIndex = promos.length - 1;
      });
    }
  }

  Future<void> pickLoyaltyImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      final bytes = await image.readAsBytes();
      setState(() {
        loyaltyOffers.add(PromoItem(imageFile: File(image.path), imageBytes: bytes));
        loyaltyIndex = loyaltyOffers.length - 1;
      });
    }
  }

  void prevPromo() => setState(() {
        if (promoIndex > 0) promoIndex--;
      });

  void nextPromo() => setState(() {
        if (promoIndex < promos.length - 1) promoIndex++;
      });

  void prevLoyalty() => setState(() {
        if (loyaltyIndex > 0) loyaltyIndex--;
      });

  void nextLoyalty() => setState(() {
        if (loyaltyIndex < loyaltyOffers.length - 1) loyaltyIndex++;
      });

  void deletePromo(int index) {
    setState(() {
      promos.removeAt(index);
      if (promoIndex >= promos.length) promoIndex = promos.length - 1;
    });
  }

  void deleteLoyalty(int index) {
    setState(() {
      loyaltyOffers.removeAt(index);
      if (loyaltyIndex >= loyaltyOffers.length) loyaltyIndex = loyaltyOffers.length - 1;
    });
  }

  void goToSummaryPage() {
    List<SelectedItem> selectedItems = [];

    if (restaurantPlacement) {
      selectedItems.add(SelectedItem(name: "Restaurant Placement", price: restaurantPrice));
    }
    if (promoPlacement) {
      selectedItems.add(SelectedItem(name: "Promo Placement", price: promoPrice));
    }
    if (loyaltyPlacement) {
      selectedItems.add(SelectedItem(name: "Loyalty Placement", price: loyaltyPrice));
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SummaryPage(selectedItems: selectedItems),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Right Panel Page"),
        backgroundColor: Colors.orange,
      ),
      body: Row(
        children: [
          // PHONE PREVIEW
          Expanded(
            child: Center(
              child: Container(
                width: phoneWidth,
                height: phoneHeight,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(40),
                  boxShadow: [
                    BoxShadow(color: Colors.grey.withOpacity(0.5), blurRadius: 12)
                  ],
                  border: Border.all(color: Colors.black, width: 4),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(38),
                  child: Container(
                    color: Colors.white,
                    child: Column(
                      children: [
                        Container(height: 28, color: Colors.white),
                        const SizedBox(height: 8),
                        Container(
                          height: 40,
                          width: double.infinity,
                          color: Colors.orange,
                          alignment: Alignment.center,
                          child: const Text(
                            "Restaurant Name",
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Your Restaurant',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 10),
                              ),
                              Row(
                                children: [
                                  Text(
                                    'Promos (${promos.length})',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold, fontSize: 10),
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  Text(
                                    'Loyalty (${loyaltyOffers.length})',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold, fontSize: 10),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(
                            children: [
                              const SizedBox(width: 90),
                              Expanded(
                                child: Center(
                                  child: InkWell(
                                    onTap: prevPromo,
                                    child:
                                        const Icon(Icons.keyboard_arrow_up, size: 22),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Center(
                                  child: InkWell(
                                    onTap: prevLoyalty,
                                    child:
                                        const Icon(Icons.keyboard_arrow_up, size: 22),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(
                            children: [
                              Column(
                                children: [
                                  Container(
                                    width: 90,
                                    height: 90,
                                    decoration: BoxDecoration(
                                      color: Colors.grey[200],
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: (logoBytes != null)
                                          ? Image.memory(logoBytes!, fit: BoxFit.cover)
                                          : (logoFile != null
                                              ? Image.file(logoFile!, fit: BoxFit.cover)
                                              : const Center(
                                                  child: Icon(Icons.restaurant_menu,
                                                      size: 32, color: Colors.grey))),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Container(
                                  width: double.infinity,
                                  height: 90,
                                  decoration: BoxDecoration(
                                      color: Colors.grey[200],
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: Colors.grey[300]!)),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: promos.isEmpty
                                        ? const Center(
                                            child: Icon(Icons.local_offer,
                                                size: 28, color: Colors.grey))
                                        : (promos[promoIndex].imageBytes != null
                                            ? Image.memory(
                                                promos[promoIndex].imageBytes!,
                                                fit: BoxFit.cover)
                                            : (promos[promoIndex].imageFile != null
                                                ? Image.file(
                                                    promos[promoIndex].imageFile!,
                                                    fit: BoxFit.cover)
                                                : const SizedBox())),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Container(
                                  width: double.infinity,
                                  height: 90,
                                  decoration: BoxDecoration(
                                      color: Colors.grey[200],
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: Colors.grey[300]!)),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: loyaltyOffers.isEmpty
                                        ? const Center(
                                            child: Icon(Icons.card_giftcard,
                                                size: 28, color: Colors.grey))
                                        : (loyaltyOffers[loyaltyIndex].imageBytes != null
                                            ? Image.memory(
                                                loyaltyOffers[loyaltyIndex].imageBytes!,
                                                fit: BoxFit.cover)
                                            : (loyaltyOffers[loyaltyIndex].imageFile != null
                                                ? Image.file(
                                                    loyaltyOffers[loyaltyIndex].imageFile!,
                                                    fit: BoxFit.cover)
                                                : const SizedBox())),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(
                            children: [
                              const SizedBox(width: 90),
                              Expanded(
                                child: Center(
                                  child: InkWell(
                                    onTap: nextPromo,
                                    child: const Icon(Icons.keyboard_arrow_down,
                                        size: 22),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Center(
                                  child: InkWell(
                                    onTap: nextLoyalty,
                                    child: const Icon(Icons.keyboard_arrow_down,
                                        size: 22),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Right Panel
          Container(
            width: 500,
            height: 600,
            color: Colors.grey[200],
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Optional Subscriptions",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),

                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          "Restaurant placement on app",
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                      Checkbox(
                        value: restaurantPlacement,
                        onChanged: (value) {
                          setState(() => restaurantPlacement = value!);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Promo Section
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          "Promo placement on app",
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                      Checkbox(
                        value: promoPlacement,
                        onChanged: (value) {
                          setState(() => promoPlacement = value!);
                        },
                      ),
                      IconButton(
                        onPressed: pickPromoImage,
                        icon: const Icon(Icons.add_circle, color: Colors.green),
                      )
                    ],
                  ),
                  const SizedBox(height: 10),

                  Column(
                    children: List.generate(promos.length, (index) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                color: Colors.grey[400],
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: promos[index].imageBytes != null
                                  ? Image.memory(promos[index].imageBytes!, fit: BoxFit.cover)
                                  : Image.file(promos[index].imageFile!, fit: BoxFit.cover),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                onChanged: (val) => promos[index].description = val,
                                decoration: InputDecoration(
                                  labelText: 'Description (30 characters MAX)',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => deletePromo(index),
                            ),
                          ],
                        ),
                      );
                    }),
                  ),

                  const SizedBox(height: 20),

                  // Loyalty Section
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          "Loyalty offers placement on app",
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                      Checkbox(
                        value: loyaltyPlacement,
                        onChanged: (value) {
                          setState(() => loyaltyPlacement = value!);
                        },
                      ),
                      IconButton(
                        onPressed: pickLoyaltyImage,
                        icon: const Icon(Icons.add_circle, color: Colors.green),
                      )
                    ],
                  ),
                  const SizedBox(height: 10),

                  Column(
                    children: List.generate(loyaltyOffers.length, (index) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                color: Colors.grey[400],
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: loyaltyOffers[index].imageBytes != null
                                  ? Image.memory(loyaltyOffers[index].imageBytes!, fit: BoxFit.cover)
                                  : Image.file(loyaltyOffers[index].imageFile!, fit: BoxFit.cover),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                onChanged: (val) => loyaltyOffers[index].description = val,
                                decoration: InputDecoration(
                                  labelText: 'Description (30 characters MAX)',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => deleteLoyalty(index),
                            ),
                          ],
                        ),
                      );
                    }),
                  ),

                  const SizedBox(height: 20),

                  ElevatedButton(
                    onPressed: goToSummaryPage,
                    child: const Text("Next Page"),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}


// ---------------- DATA CLASSES ----------------
class MenuItem {
  final String name;
  final String description;
  final List<String> modifiers;
  final double price;
  final File? imageFile;
  final Uint8List? imageBytes;

  MenuItem({
    required this.name,
    required this.description,
    required this.modifiers,
    required this.price,
    this.imageFile,
    this.imageBytes,
  });
}

class PromoItem {
  File? imageFile;
  Uint8List? imageBytes;
  String description = "";

  PromoItem({this.imageFile, this.imageBytes, this.description = ""});
}
