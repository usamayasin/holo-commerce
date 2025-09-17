import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/cart_item.dart';
import '../../domain/repositories/cart_repository.dart';
import '../../../product_list/domain/entities/product.dart';
import '../models/cart_item_model.dart';

class CartRepositoryImpl implements CartRepository {
  CartRepositoryImpl(this._prefs);

  final SharedPreferences _prefs;
  static const String _cartKey = 'cart_items';

  @override
  Future<List<CartItem>> getCartItems() async {
    try {
      if (!_prefs.containsKey(_cartKey)) return [];

      final cartJson = _prefs.getString(_cartKey);
      if (cartJson == null || cartJson.isEmpty) return [];

      final List<dynamic> cartList = jsonDecode(cartJson);
      return cartList
          .map(
            (item) =>
                CartItemModel.fromJson(item as Map<String, dynamic>).toDomain(),
          )
          .toList();
    } catch (e) {
      print('Error loading cart: $e');
      // Clear corrupted data
      try {
        await _prefs.remove(_cartKey);
      } catch (_) {}
      return [];
    }
  }

  @override
  Future<void> addToCart(Product product, int quantity) async {
    try {
      final cartItems = await getCartItems();
      final existingIndex = cartItems.indexWhere(
        (item) => item.product.id == product.id,
      );

      if (existingIndex != -1) {
        // Update existing item quantity
        final existingItem = cartItems[existingIndex];
        cartItems[existingIndex] = existingItem.copyWith(
          quantity: existingItem.quantity + quantity,
        );
      } else {
        // Add new item
        cartItems.add(CartItem(product: product, quantity: quantity));
      }

      await _saveCartItems(cartItems);
    } catch (e) {
      print('Error adding to cart: $e');
      rethrow;
    }
  }

  @override
  Future<void> removeFromCart(int productId) async {
    try {
      final cartItems = await getCartItems();
      cartItems.removeWhere((item) => item.product.id == productId);
      await _saveCartItems(cartItems);
    } catch (e) {
      print('Error removing from cart: $e');
      rethrow;
    }
  }

  @override
  Future<void> updateQuantity(int productId, int quantity) async {
    try {
      if (quantity <= 0) {
        await removeFromCart(productId);
        return;
      }

      final cartItems = await getCartItems();
      final existingIndex = cartItems.indexWhere(
        (item) => item.product.id == productId,
      );

      if (existingIndex != -1) {
        cartItems[existingIndex] = cartItems[existingIndex].copyWith(
          quantity: quantity,
        );
        await _saveCartItems(cartItems);
      }
    } catch (e) {
      print('Error updating quantity: $e');
      rethrow;
    }
  }

  @override
  Future<void> clearCart() async {
    try {
      await _prefs.remove(_cartKey);
    } catch (e) {
      print('Error clearing cart: $e');
      rethrow;
    }
  }

  Future<void> _saveCartItems(List<CartItem> cartItems) async {
    try {
      final cartJson = jsonEncode(
        cartItems
            .map((item) => CartItemModel.fromDomain(item).toJson())
            .toList(),
      );
      await _prefs.setString(_cartKey, cartJson);
    } catch (e) {
      print('Error saving cart: $e');
      rethrow;
    }
  }
}
