import '../../../../core/errors/failure.dart';
import '../../../../core/errors/network_exceptions.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_remote_data_source.dart';
import '../datasources/product_local_data_source.dart';

class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl(this._remote, this._local);

  final ProductRemoteDataSource _remote;
  final ProductLocalDataSource _local;

  @override
  Future<List<Product>> fetchProducts() async {
    try {
      // Try to fetch from remote API first
      final models = await _remote.fetchProducts();
      final products = models.map((m) => m.toDomain()).toList(growable: false);

      // Cache the products for offline use
      await _local.cacheProducts(models);

      return products;
    } on Failure {
      // If remote fails, try to get cached products
      print('Remote fetch failed, trying cached products...');
      return await getCachedProducts();
    } on Object catch (e) {
      // If it's a network error, try cached products
      print('Network error, trying cached products...');
      try {
        return await getCachedProducts();
      } catch (_) {
        // If cached products also fail, throw the original error
        throw NetworkExceptions.fromDio(e);
      }
    }
  }

  @override
  Future<Product> fetchProductById(int id) async {
    try {
      final model = await _remote.fetchProductById(id);
      return model.toDomain();
    } on Failure {
      rethrow;
    } on Object catch (e) {
      throw NetworkExceptions.fromDio(e);
    }
  }

  @override
  Future<List<Product>> getCachedProducts() async {
    try {
      final models = await _local.getCachedProducts();
      return models.map((m) => m.toDomain()).toList(growable: false);
    } catch (e) {
      print('Error loading cached products: $e');
      return [];
    }
  }
}
