// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:horeca_app/screens/cuisine_restaurants_page.dart';
//import 'package:horeca_app/screens/offerspage.dart';
import 'package:horeca_app/screens/menubar.dart';
import 'package:horeca_app/screens/restaurant_detail_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  TextEditingController txtSearch = TextEditingController();
  final supabase = Supabase.instance.client;
  List<Map<String, dynamic>> searchResults = [];
  bool isLoadingSearch = false;

  Future<List<Map<String, dynamic>>> fetchRestaurants() async {
    final response = await supabase.from('restaurants').select();
    return List<Map<String, dynamic>>.from(response);
  }

  Future<void> _getUserLocation() async {
    setState(() => isGettingLocation = true);

    final permission = await Permission.location.request();
    if (!permission.isGranted) {
      setState(() {
        currentAddress = "Location permission denied";
        isGettingLocation = false;
      });
      return;
    }

    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    currentPosition = LatLng(position.latitude, position.longitude);

    List<Placemark> placemarks =
        await placemarkFromCoordinates(position.latitude, position.longitude);

    Placemark place = placemarks[0];
    setState(() {
      currentAddress =
          "${place.street}, ${place.locality}, ${place.administrativeArea}";
      isGettingLocation = false;
    });
  }

  String currentAddress = "Fetching Location...";
  LatLng? currentPosition;
  bool isGettingLocation = false;

  final List<String> locations = ["Home", "Office"];
  String selectedLocation = "Home";

  final List<Map<String, String>> categories = [
    {"name": "Chinese", "image": "assets/menu/chinese.jpg"},
    {"name": "Italian", "image": "assets/menu/Italian.jpg"},
    {"name": "Indian", "image": "assets/menu/Indian.jpg"},
    {"name": "Indonesian", "image": "assets/menu/Indonesian.jpg"},
    {"name": "Mexican", "image": "assets/menu/Mexican.png"},
    {"name": "Thai", "image": "assets/menu/Thai.jpg"},
  ];

  final List<Map<String, String>> offers = [
    {"name": "10% off pizza", "image": "assets/offers/pizzahut.jpg"},
    {"name": "Free dessert with 50", "image": "assets/offers/freedessert.jpg"},
    {"name": "Combo meals", "image": "assets/offers/combo.jpg"},
  ];

  final List<Map<String, dynamic>> loyaltyPoints = [
    {"name": "1000 points ", "points": 120, "image": "assets/loyalty/mds.jpg"},
    {"name": "100 points", "points": 50, "image": "assets/loyalty/kfc.png"},
    {"name": "500 points", "points": 200, "image": "assets/loyalty/pizza.png"},
    {"name": "250 points", "points": 150, "image": "assets/loyalty/pasta.jpg"},
  ];

  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _getUserLocation();
  }

  @override
  Widget build(BuildContext context) {
    return Menubar(
      userName: "Laizel",
      points: 120,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.only(top: 0, bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 0.3),

                // ✅ Location dropdown
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border:
                          Border.all(color: const Color(0xFF51ae33), width: 1.2),
                      color: Colors.white,
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.location_on, color: Color(0xFF51ae33)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: selectedLocation,
                              icon: const Icon(Icons.arrow_drop_down,
                                  color: Color(0xFF51ae33)),
                              isExpanded: true,
                              items: [
                                DropdownMenuItem(
                                  child: Text(
                                    currentAddress,
                                    style: const TextStyle(
                                      color: Colors.black,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                ...locations.map((location) {
                                  return DropdownMenuItem(
                                    value: location,
                                    child: Text(
                                      location,
                                      style: const TextStyle(
                                        color: Colors.black,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  );
                                // ignore: unnecessary_to_list_in_spreads
                                }).toList(),
                              ],
                              onChanged: (value) {
                                setState(() {
                                  selectedLocation = value!;
                                });
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 0.5),

                // ✅ Search Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: TextField(
                    controller: txtSearch,
                    decoration: InputDecoration(
                      hintText: "Search Dish/Cuisine/Restaurant",
                      prefixIcon:
                          const Icon(Icons.search, color: Color(0xFF51ae33)),
                      contentPadding:
                          const EdgeInsets.symmetric(vertical: 12),
                      focusedBorder: OutlineInputBorder(
                        borderSide: const BorderSide(
                            color: Color(0xFF51ae33), width: 1.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderSide: const BorderSide(
                            color: Color(0xFFc1bbb4), width: 1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 5),

                // ✅ Cuisines
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    "Cuisines",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 0.25),
                SizedBox(
                  height: 140,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => RestaurantsPage(
                                cuisineName: categories[index]['name']!,
                              ),
                            ),
                          );
                        },
                        child: Container(
                          width: 150,
                          margin: const EdgeInsets.all(8),
                          child: Column(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.asset(
                                  categories[index]['image']!,
                                  height: 100,
                                  width: 150,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(height: 0.5),
                              Text(
                                categories[index]['name']!,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 5),

                // ✅ Popular Restaurants (Supabase)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    "Popular Restaurants",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 0.5),
                SizedBox(
                  height: 150,
                  child: FutureBuilder<List<Map<String, dynamic>>>(
                    future: fetchRestaurants(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final restaurants = snapshot.data!;
                      return ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        itemCount: restaurants.length,
                        itemBuilder: (context, index) {
                          final restaurant = restaurants[index];
                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => RestaurantDetailPage(
                                    restaurantId: restaurant['id'],
                                    restaurantName:
                                        restaurant['name'].toString(),
                                  ),
                                ),
                              );
                            },
                            child: Container(
                              width: 150,
                              margin: const EdgeInsets.all(8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.asset(
                                      restaurant['image_url'] ??
                                          'assets/placeholder.png',
                                      height: 100,
                                      width: 150,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  const SizedBox(height: 0.5),
                                  Text(
                                    restaurant['name'] ?? '',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),

                const SizedBox(height: 0.5),

                // ✅ Offers Section (modified navigation)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    "Top promos",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 0.5),
                SizedBox(
                  height: 150,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    itemCount: offers.length,
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        onTap: () {
                          // ✅ Navigate to Promos Page with selected promo name
                          Navigator.pushNamed(
                            context,
                            '/Promos',
                            arguments: {
                              'selectedPromo': offers[index]['name'],
                            },
                          );
                        },
                        child: Container(
                          width: 150,
                          margin: const EdgeInsets.all(8),
                          child: Column(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(5),
                                child: Image.asset(
                                  offers[index]['image']!,
                                  height: 100,
                                  width: 150,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(height: 0.5),
                              Text(
                                offers[index]['name']!,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 5),

                // ✅ Loyalty Points
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    "Loyalty Offers",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 0.5),
                SizedBox(
                  height: 150,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    itemCount: loyaltyPoints.length,
                    itemBuilder: (context, index) {
                      return Container(
                        width: 150,
                        margin: const EdgeInsets.all(8),
                        child: Column(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.asset(
                                loyaltyPoints[index]['image']!,
                                height: 100,
                                width: 150,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(height: 0.5),
                            Text(
                              loyaltyPoints[index]['name']!,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 4),
              ],
            ),
          ),
        ),

        // ✅ Bottom Navigation Bar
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
            BottomNavigationBarItem(
                icon: Icon(Icons.local_offer), label: "Promos"),
            BottomNavigationBarItem(icon: Icon(Icons.star), label: "Loyalty"),
            BottomNavigationBarItem(
                icon: Icon(Icons.shopping_cart), label: "Cart"),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: "Account"),
          ],
        ),
      ),
    );
  }
}
