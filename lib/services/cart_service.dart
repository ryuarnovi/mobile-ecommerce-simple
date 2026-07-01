import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/cart_item.dart';

class CartService {
  static const String _cartKey = 'cart_items';

  // Get all cart items
  static Future<List<CartItem>> getCartItems() async {
    final prefs = await SharedPreferences.getInstance();
    final cartData = prefs.getString(_cartKey);
    
    if (cartData == null) return [];
    
    try {
      final List<dynamic> decoded = json.decode(cartData);
      return decoded.map((item) => CartItem.fromMap(item)).toList();
    } catch (e) {
      return [];
    }
  }

  static int _parsePrice(dynamic price) {
    if (price == null) return 0;
    if (price is int) return price;
    if (price is double) return price.round();

    final raw = price.toString().trim();
    final cleaned = raw.replaceAll(RegExp(r'[^0-9\.-]'), '');
    final intValue = int.tryParse(cleaned);
    if (intValue != null) return intValue;

    final doubleValue = double.tryParse(cleaned);
    if (doubleValue != null) return doubleValue.round();

    return 0;
  }

  // Add product to cart
  static Future<void> addToCart(dynamic product) async {
    final cartItems = await getCartItems();
    
    final cartItem = CartItem(
      id: product['id'],
      name: product['name'],
      imageUrl: product['image_url'] ?? '',
      price: _parsePrice(product['price']),
      brand: product['brand'] ?? 'Tidak tersedia',
      category: product['category'] ?? 'Tidak tersedia',
    );

    // Check if item already exists
    final existingIndex = cartItems.indexWhere((item) => item.id == cartItem.id);
    
    if (existingIndex != -1) {
      // Increase quantity
      cartItems[existingIndex] = cartItems[existingIndex].copyWith(
        quantity: cartItems[existingIndex].quantity + 1
      );
    } else {
      // Add new item
      cartItems.add(cartItem);
    }

    await _saveCartItems(cartItems);
  }

  // Update item quantity
  static Future<void> updateQuantity(int productId, int quantity) async {
    if (quantity <= 0) {
      await removeFromCart(productId);
      return;
    }

    final cartItems = await getCartItems();
    
    final index = cartItems.indexWhere((item) => item.id == productId);
    if (index != -1) {
      cartItems[index] = cartItems[index].copyWith(quantity: quantity);
      await _saveCartItems(cartItems);
    }
  }

  // Remove item from cart
  static Future<void> removeFromCart(int productId) async {
    final cartItems = await getCartItems();
    
    cartItems.removeWhere((item) => item.id == productId);
    await _saveCartItems(cartItems);
  }

  // Clear all items
  static Future<void> clearCart() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cartKey);
  }

  // Get total items count
  static Future<int> getTotalItems() async {
    final cartItems = await getCartItems();
    int total = 0;
    for (var item in cartItems) {
      total += item.quantity;
    }
    return total;
  }

  // Get total price
  static Future<int> getTotalPrice() async {
    final cartItems = await getCartItems();
    int total = 0;
    for (var item in cartItems) {
      total += item.price * item.quantity;
    }
    return total;
  }

  // Save cart items to storage
  static Future<void> _saveCartItems(List<CartItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = json.encode(items.map((item) => item.toMap()).toList());
    await prefs.setString(_cartKey, encoded);
  }
}