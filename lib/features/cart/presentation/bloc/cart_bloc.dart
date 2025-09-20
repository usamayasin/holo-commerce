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
      final cartItems = await _cartRepository.getCartItems();
      emit(CartLoaded(cartItems));
    } on Failure catch (failure) {
      emit(CartError(failure));
    } catch (e) {
      emit(CartError(Failure(e.toString())));
    }
  }

  Future<void> _onAddItem(AddItem event, Emitter<CartState> emit) async {
    try {
      await _cartRepository.addToCart(event.product, event.quantity);
      final cartItems = await _cartRepository.getCartItems();
      emit(CartLoaded(cartItems));
    } on Failure catch (failure) {
      emit(CartError(failure));
    } catch (e) {
      emit(CartError(Failure(e.toString())));
    }
  }

  Future<void> _onRemoveItem(RemoveItem event, Emitter<CartState> emit) async {
    try {
      await _cartRepository.removeFromCart(event.productId);
      final cartItems = await _cartRepository.getCartItems();
      emit(CartLoaded(cartItems));
    } on Failure catch (failure) {
      emit(CartError(failure));
    } catch (e) {
      emit(CartError(Failure(e.toString())));
    }
  }

  Future<void> _onUpdateQuantity(
    UpdateQuantity event,
    Emitter<CartState> emit,
  ) async {
    try {
      await _cartRepository.updateQuantity(event.productId, event.quantity);
      final cartItems = await _cartRepository.getCartItems();
      emit(CartLoaded(cartItems));
    } on Failure catch (failure) {
      emit(CartError(failure));
    } catch (e) {
      emit(CartError(Failure(e.toString())));
    }
  }

  Future<void> _onClearCart(ClearCart event, Emitter<CartState> emit) async {
    try {
      await _cartRepository.clearCart();
      emit(CartLoaded([]));
    } on Failure catch (failure) {
      emit(CartError(failure));
    } catch (e) {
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
