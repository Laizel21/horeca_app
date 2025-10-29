import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'restaurant_detail_page.dart'; // This is your restaurant detail page

class PopularRestaurantsPage extends StatefulWidget {
  const PopularRestaurantsPage({super.key});

  @override
  State<PopularRestaurantsPage> createState() => _PopularRestaurantsPageState();
}

class _PopularRestaurantsPageState extends State<PopularRestaurantsPage> {
  final supabase = Supabase.instance.client;
  List<dynamic> restaurants = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchRestaurants();
  }

  Future<void> fetchRestaurants() async {
    try {
      final response = await supabase.from('restaurants').select();

      setState(() {
        restaurants = response;
        isLoading = false;
      });
    } catch (error) {
      // ignore: avoid_print
      print('Error fetching restaurants: $error');
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Popular Restaurants'),
        backgroundColor: const Color(0xFFee7402),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFee7402)))
          : restaurants.isEmpty
              ? const Center(
                  child: Text(
                    'No restaurants found.',
                    style: TextStyle(fontSize: 16),
                  ),
                )
              : ListView.builder(
                  itemCount: restaurants.length,
                  itemBuilder: (context, index) {
                    final restaurant = restaurants[index];
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => RestaurantDetailPage(
                              restaurantId: restaurant['id'],
                              restaurantName: restaurant['name'],
                            ),
                          ),
                        );
                      },
                      child: Card(
                        elevation: 3,
                        margin:
                            const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(10),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              restaurant['image_url'] ?? '',
                              width: 70,
                              height: 70,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(Icons.image_not_supported,
                                      color: Color(0xFFc1bbb4), size: 50),
                            ),
                          ),
                          title: Text(
                            restaurant['name'] ?? 'Unnamed Restaurant',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          subtitle: Text(
                            restaurant['description'] ??
                                'Delicious food served fresh!',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.star,
                                      color: Colors.amber, size: 18),
                                  const SizedBox(width: 3),
                                  Text(
                                    '${restaurant['rating'] ?? '4.5'}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${restaurant['delivery_time'] ?? '30 min'}',
                                style: const TextStyle(
                                    color: Colors.grey, fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
