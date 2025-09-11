import '../../../../core/errors/failure.dart';
import '../../../../core/errors/network_exceptions.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_remote_data_source.dart';

class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl(this._remote);

  final ProductRemoteDataSource _remote;

  @override
  Future<List<Product>> fetchProducts() async {
    try {
      final models = await _remote.fetchProducts();
      return models.map((m) => m.toDomain()).toList(growable: false);
    } on Failure {
      rethrow;
    } on Object catch (e) {
      // Map any Dio or unknown errors into a domain Failure for now
      throw NetworkExceptions.fromDio(e);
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
}
