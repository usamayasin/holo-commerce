import '../entities/product.dart';

abstract class ProductRepository {
  Future<List<Product>> fetchProducts();
  Future<Product> fetchProductById(int id);
  Future<List<Product>> getCachedProducts();
}
