import '../../../product_list/domain/entities/product.dart';
import '../../../../core/errors/failure.dart';

abstract class ProductDetailsState {}

class ProductDetailsInitial extends ProductDetailsState {}

class ProductDetailsLoading extends ProductDetailsState {}

class ProductDetailsLoaded extends ProductDetailsState {
  ProductDetailsLoaded(this.product);

  final Product product;
}

class ProductDetailsError extends ProductDetailsState {
  ProductDetailsError(this.failure);

  final Failure failure;
}
