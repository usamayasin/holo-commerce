import '../../../product_list/domain/entities/product.dart';

abstract class CartEvent {}

class LoadCart extends CartEvent {}

class AddItem extends CartEvent {
  AddItem(this.product, this.quantity);

  final Product product;
  final int quantity;
}

class RemoveItem extends CartEvent {
  RemoveItem(this.productId);

  final int productId;
}

class UpdateQuantity extends CartEvent {
  UpdateQuantity(this.productId, this.quantity);

  final int productId;
  final int quantity;
}

class ClearCart extends CartEvent {}
