import '../../../product_list/domain/entities/product.dart';
import '../../../product_list/domain/repositories/product_repository.dart';

class GetProductDetails {
  GetProductDetails(this._repository);

  final ProductRepository _repository;

  Future<Product> call(int id) async {
    return _repository.fetchProductById(id);
  }
}
