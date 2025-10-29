// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:horeca_app/screens/cartpage.dart';
import 'package:horeca_app/screens/models/cart_item.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RestaurantDetailPage extends StatefulWidget {
  final String restaurantId; // Supabase UUID
  final String restaurantName;

  const RestaurantDetailPage({
    super.key,
    required this.restaurantId,
    required this.restaurantName,
  });

  @override
  State<RestaurantDetailPage> createState() => _RestaurantDetailPageState();
}

class _RestaurantDetailPageState extends State<RestaurantDetailPage> {
  final supabase = Supabase.instance.client;
  List<dynamic> menuItems = [];
  bool isLoading = true;

  // 🛒 Cart state
  List<CartItem> cartItems = [];

  // ✅ Add to cart
  void addToCart(Map<String, dynamic> item) {
    setState(() {
      final index =
          cartItems.indexWhere((cartItem) => cartItem.id == item['id']);
      if (index != -1) {
        cartItems[index].quantity++;
      } else {
        cartItems.add(CartItem(
          id: item['id'],
          name: item['name'],
          price: double.tryParse(item['price'].toString()) ?? 0,
        ));
      }
    });
  }

  // ✅ Remove from cart
  void removeFromCart(String id) {
    setState(() {
      cartItems.removeWhere((cartItem) => cartItem.id == id);
    });
  }

  @override
  void initState() {
    super.initState();
    fetchMenuItems();
  }

  // ✅ Fetch menu items from Supabase
  Future<void> fetchMenuItems() async {
    try {
      final response = await supabase
          .from('restaurant_menu_items')
          .select()
          .eq('restaurant_id', widget.restaurantId);

      setState(() {
        menuItems = response;
        isLoading = false;
      });
    } catch (error) {
      // ignore: avoid_print
      print('Error fetching menu items: $error');
      setState(() => isLoading = false);
    }
  }

  // ✅ Calculate total items and total price
  int get totalItems =>
      cartItems.fold(0, (sum, item) => sum + item.quantity);
  double get totalPrice =>
      cartItems.fold(0, (sum, item) => sum + (item.price * item.quantity));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${widget.restaurantName} Menu',
          style: const TextStyle(
              color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFFee7402),
        elevation: 0,
        iconTheme: const IconThemeData(
          color: Colors.white,
        ),
      ),

      // ✅ Updated Floating Cart Checkout Bar
      bottomNavigationBar: cartItems.isEmpty
          ? const SizedBox.shrink()
          : Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.transparent,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 6,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SizedBox(
                height: 52,
              child: Container(
                decoration: BoxDecoration(
                  color: Color(0xFFc1bbb4),
                  borderRadius: BorderRadius.circular(12),
                  border:
                      Border.all(color: const Color(0xFF51ae33), width: 1.2),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '$totalItems item${totalItems > 1 ? 's' : ''}',
                      style: const TextStyle(
                        color: Colors.black87,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => CartPage(
                              cartItems: cartItems,
                              onRemove: removeFromCart,
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF51ae33),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'Checkout • AED ${totalPrice.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

      body: SafeArea(
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Color(0xFFee7402)),
              )
            : menuItems.isEmpty
                ? const Center(
                    child: Text(
                      "No menu items found.",
                      style: TextStyle(fontSize: 16),
                    ),
                  )
                : ListView.builder(
                    physics: const ClampingScrollPhysics(),
                    padding: EdgeInsets.zero,
                    itemCount: menuItems.length,
                    itemBuilder: (context, index) {
                      final item = menuItems[index];

                      final existingItemIndex = cartItems
                          .indexWhere((cartItem) => cartItem.id == item['id']);
                      final quantity = existingItemIndex != -1
                          ? cartItems[existingItemIndex].quantity
                          : 0;

                      return Card(
                        elevation: 3,
                        margin: const EdgeInsets.symmetric(
                            vertical: 6, horizontal: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              //  Item Image
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  item['image_url'] ?? '',
                                  width: 70,
                                  height: 70,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(Icons.fastfood,
                                          size: 40, color: Colors.grey),
                                ),
                              ),
                              const SizedBox(width: 12),

                              //  Name + Description
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item['name'] ?? 'Unnamed Item',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      item['description'] ?? '',
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(width: 10),

                              // 💰 Price + Plus/Minus Buttons
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    'AED ${item['price'].toString()}',
                                    style: const TextStyle(
                                      color: Color(0xFF51ae33),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(height: 6),

                                  // ✅ Plus / Minus quantity row
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // MINUS button
                                      IconButton(
                                        icon: const Icon(
                                            Icons.remove_circle_outline),
                                        color: quantity > 0
                                            ? const Color(0xFF51ae33)
                                            : Colors.grey,
                                        onPressed: quantity > 0
                                            ? () {
                                                setState(() {
                                                  if (cartItems[
                                                              existingItemIndex]
                                                          .quantity >
                                                      1) {
                                                    cartItems[
                                                            existingItemIndex]
                                                        .quantity--;
                                                  } else {
                                                    cartItems.removeAt(
                                                        existingItemIndex);
                                                  }
                                                });
                                              }
                                            : null,
                                      ),

                                      // QUANTITY label
                                      Text(
                                        quantity.toString(),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),

                                      // PLUS button
                                      IconButton(
                                        icon: const Icon(
                                            Icons.add_circle_outline),
                                        color: const Color(0xFFee7402),
                                        onPressed: () {
                                          setState(() {
                                            if (existingItemIndex != -1) {
                                              cartItems[existingItemIndex]
                                                  .quantity++;
                                            } else {
                                              cartItems.add(CartItem(
                                                id: item['id'],
                                                name: item['name'],
                                                price: double.tryParse(
                                                        item['price']
                                                            .toString()) ??
                                                    0,
                                              ));
                                            }
                                          });
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
