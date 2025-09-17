import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/product_model.dart';

abstract class ProductLocalDataSource {
  Future<List<ProductModel>> getCachedProducts();
  Future<void> cacheProducts(List<ProductModel> products);
  Future<void> clearCache();
}

class ProductLocalDataSourceImpl implements ProductLocalDataSource {
  ProductLocalDataSourceImpl(this._prefs);

  final SharedPreferences _prefs;
  static const String _productsKey = 'cached_products';

  @override
  Future<List<ProductModel>> getCachedProducts() async {
    try {
      final productsJson = _prefs.getString(_productsKey);
      if (productsJson == null || productsJson.isEmpty) return [];

      final List<dynamic> productsList = jsonDecode(productsJson);
      return productsList
          .map(
            (product) => ProductModel.fromJson(product as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      print('Error loading cached products: $e');
      return [];
    }
  }

  @override
  Future<void> cacheProducts(List<ProductModel> products) async {
    try {
      final productsJson = jsonEncode(
        products.map((product) => product.toJson()).toList(),
      );
      await _prefs.setString(_productsKey, productsJson);
    } catch (e) {
      print('Error caching products: $e');
      rethrow;
    }
  }

  @override
  Future<void> clearCache() async {
    try {
      await _prefs.remove(_productsKey);
    } catch (e) {
      print('Error clearing product cache: $e');
      rethrow;
    }
  }
}
