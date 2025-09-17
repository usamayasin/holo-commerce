import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/cart_repository.dart';
import '../../../../core/errors/failure.dart';
import '../../../product_list/domain/entities/product.dart';
import 'cart_event.dart';
import 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc(this._cartRepository) : super(CartInitial()) {
    on<LoadCart>(_onLoadCart);
    on<AddItem>(_onAddItem);
    on<RemoveItem>(_onRemoveItem);
    on<UpdateQuantity>(_onUpdateQuantity);
    on<ClearCart>(_onClearCart);
  }

  final CartRepository _cartRepository;

  Future<void> _onLoadCart(LoadCart event, Emitter<CartState> emit) async {
    emit(CartLoading());
    try {
      print('Loading cart items...');
      final cartItems = await _cartRepository.getCartItems();
      print('Loaded ${cartItems.length} cart items');
      emit(CartLoaded(cartItems));
    } on Failure catch (failure) {
      print('Cart loading failure: ${failure.message}');
      emit(CartError(failure));
    } catch (e) {
      print('Unexpected error loading cart: $e');
      emit(CartError(Failure(e.toString())));
    }
  }

  Future<void> _onAddItem(AddItem event, Emitter<CartState> emit) async {
    try {
      print('Adding item to cart: ${event.product.title}');
      await _cartRepository.addToCart(event.product, event.quantity);
      final cartItems = await _cartRepository.getCartItems();
      emit(CartLoaded(cartItems));
    } on Failure catch (failure) {
      print('Add item failure: ${failure.message}');
      emit(CartError(failure));
    } catch (e) {
      print('Unexpected error adding item: $e');
      emit(CartError(Failure(e.toString())));
    }
  }

  Future<void> _onRemoveItem(RemoveItem event, Emitter<CartState> emit) async {
    try {
      print('Removing item from cart: ${event.productId}');
      await _cartRepository.removeFromCart(event.productId);
      final cartItems = await _cartRepository.getCartItems();
      emit(CartLoaded(cartItems));
    } on Failure catch (failure) {
      print('Remove item failure: ${failure.message}');
      emit(CartError(failure));
    } catch (e) {
      print('Unexpected error removing item: $e');
      emit(CartError(Failure(e.toString())));
    }
  }

  Future<void> _onUpdateQuantity(
    UpdateQuantity event,
    Emitter<CartState> emit,
  ) async {
    try {
      print(
        'Updating quantity for item: ${event.productId} to ${event.quantity}',
      );
      await _cartRepository.updateQuantity(event.productId, event.quantity);
      final cartItems = await _cartRepository.getCartItems();
      emit(CartLoaded(cartItems));
    } on Failure catch (failure) {
      print('Update quantity failure: ${failure.message}');
      emit(CartError(failure));
    } catch (e) {
      print('Unexpected error updating quantity: $e');
      emit(CartError(Failure(e.toString())));
    }
  }

  Future<void> _onClearCart(ClearCart event, Emitter<CartState> emit) async {
    try {
      print('Clearing cart...');
      await _cartRepository.clearCart();
      emit(CartLoaded([]));
    } on Failure catch (failure) {
      print('Clear cart failure: ${failure.message}');
      emit(CartError(failure));
    } catch (e) {
      print('Unexpected error clearing cart: $e');
      emit(CartError(Failure(e.toString())));
    }
  }

  // Convenience methods
  void loadCart() => add(LoadCart());
  void addItem(Product product, int quantity) =>
      add(AddItem(product, quantity));
  void removeItem(int productId) => add(RemoveItem(productId));
  void updateItemQuantity(int productId, int quantity) =>
      add(UpdateQuantity(productId, quantity));
  void clearCart() => add(ClearCart());
}
