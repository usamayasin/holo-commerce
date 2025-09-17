import '../../domain/entities/cart_item.dart';
import '../../../../core/errors/failure.dart';

abstract class CartState {}

class CartInitial extends CartState {}

class CartLoading extends CartState {}

class CartLoaded extends CartState {
  CartLoaded(this.cartItems);

  final List<CartItem> cartItems;

  double get totalPrice =>
      cartItems.fold(0, (sum, item) => sum + item.totalPrice);

  int get totalItems => cartItems.fold(0, (sum, item) => sum + item.quantity);

  bool get isEmpty => cartItems.isEmpty;
}

class CartError extends CartState {
  CartError(this.failure);

  final Failure failure;
}
