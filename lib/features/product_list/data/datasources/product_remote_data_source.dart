import '../../../../core/errors/failure.dart';
import '../../../../core/errors/network_exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../models/product_model.dart';

abstract class ProductRemoteDataSource {
  Future<List<ProductModel>> fetchProducts();
  Future<ProductModel> fetchProductById(int id);
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  ProductRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<ProductModel>> fetchProducts() async {
    try {
      final dynamic data = await _apiClient.get<dynamic>('/products');
      if (data is List) {
        return data
            .whereType<Map<String, dynamic>>()
            .map<ProductModel>((e) => ProductModel.fromJson(e))
            .toList(growable: false);
      }
      return const <ProductModel>[];
    } on Object catch (e) {
      throw NetworkExceptions.fromDio(e);
    }
  }

  @override
  Future<ProductModel> fetchProductById(int id) async {
    try {
      final dynamic data = await _apiClient.get<dynamic>(
        '/products/' + id.toString(),
      );
      if (data is Map<String, dynamic>) {
        return ProductModel.fromJson(data);
      }
      throw StateError('Invalid response for product id ' + id.toString());
    } on Object catch (e) {
      throw NetworkExceptions.fromDio(e);
    }
  }
}
