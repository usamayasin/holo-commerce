abstract class ProductDetailsEvent {}

class FetchProductDetails extends ProductDetailsEvent {
  FetchProductDetails(this.id);

  final int id;
}
