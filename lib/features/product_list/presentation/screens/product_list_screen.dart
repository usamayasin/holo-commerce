import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart' as provider;

import '../../domain/entities/product.dart';
import '../bloc/product_list_bloc.dart';
import '../bloc/product_list_state.dart';
import '../../../cart/presentation/bloc/cart_bloc.dart';
import '../../../cart/presentation/bloc/cart_state.dart';
import '../../../cart/domain/entities/cart_item.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../core/widgets/floating_cart_button.dart';
import '../../../../core/widgets/quantity_control.dart';
import '../../../../core/theme/theme_service.dart';

class ProductListScreen extends StatelessWidget {
  const ProductListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Load cart and products when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CartBloc>().loadCart();
      context.read<ProductListBloc>().fetch();
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        centerTitle: true,
        automaticallyImplyLeading: false,
        actions: [
          // Theme toggle button
          provider.Consumer<ThemeService>(
            builder: (context, themeService, child) {
              return IconButton(
                onPressed: () => themeService.toggleTheme(),
                icon: Icon(
                  themeService.isDarkMode ? Icons.light_mode : Icons.dark_mode,
                ),
                tooltip: themeService.isDarkMode ? 'Light Mode' : 'Dark Mode',
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          BlocBuilder<ProductListBloc, ProductListState>(
            builder: (context, state) {
              if (state is ProductListLoading) {
                return const ProductListShimmer();
              }

              if (state is ProductListError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.errorContainer,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.error_outline,
                            size: 64,
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'Oops! Something went wrong',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          state.failure.message,
                          style: Theme.of(
                            context,
                          ).textTheme.bodyMedium?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 32),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              context.read<ProductListBloc>().fetch();
                            },
                            icon: const Icon(Icons.refresh),
                            label: const Text('Try Again'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  Theme.of(context).colorScheme.primary,
                              foregroundColor:
                                  Theme.of(context).colorScheme.onPrimary,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 16,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              if (state is ProductListLoaded) {
                if (state.products.isEmpty) {
                  return _buildEmptyProductsState(context);
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    context.read<ProductListBloc>().fetch();
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(
                      8,
                      8,
                      8,
                      100,
                    ), // Bottom padding for cart button
                    itemCount: state.products.length,
                    itemBuilder: (context, index) {
                      final product = state.products[index];
                      return BlocBuilder<CartBloc, CartState>(
                        builder: (context, cartState) {
                          int quantity = 0;
                          if (cartState is CartLoaded) {
                            final cartItem = cartState.cartItems.firstWhere(
                              (item) => item.product.id == product.id,
                              orElse:
                                  () => CartItem(product: product, quantity: 0),
                            );
                            quantity = cartItem.quantity;
                          }

                          return ProductTile(
                            product: product,
                            quantity: quantity,
                            onTap:
                                () => _navigateToProductDetails(
                                  context,
                                  product.id,
                                ),
                            onIncrement: () => _addToCart(context, product),
                            onDecrement:
                                () => _removeFromCart(context, product),
                          );
                        },
                      );
                    },
                  ),
                );
              }

              // Initial state
              return const Center(child: Text('Tap to load products'));
            },
          ),
          // Floating cart button
          const FloatingCartButton(),
        ],
      ),
    );
  }

  void _navigateToProductDetails(BuildContext context, int productId) {
    Navigator.of(context).pushNamed('/details', arguments: {'id': productId});
  }

  void _addToCart(BuildContext context, Product product) {
    context.read<CartBloc>().addItem(product, 1);
  }

  void _removeFromCart(BuildContext context, Product product) {
    // Get current cart state to check quantity
    final cartState = context.read<CartBloc>().state;
    if (cartState is CartLoaded) {
      final cartItem = cartState.cartItems.firstWhere(
        (item) => item.product.id == product.id,
        orElse: () => CartItem(product: product, quantity: 0),
      );

      if (cartItem.quantity > 1) {
        // Decrease quantity by 1
        context.read<CartBloc>().updateItemQuantity(
          product.id,
          cartItem.quantity - 1,
        );
      } else {
        // Remove item completely if quantity is 1
        context.read<CartBloc>().removeItem(product.id);
      }
    }
  }

  Widget _buildEmptyProductsState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.inventory_2_outlined,
                size: 64,
                color: Colors.grey[400],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No Products Available',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Check your internet connection or try again later',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.grey[500]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () {
                context.read<ProductListBloc>().fetch();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue[600],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProductTile extends StatelessWidget {
  const ProductTile({
    super.key,
    required this.product,
    required this.quantity,
    required this.onTap,
    required this.onIncrement,
    required this.onDecrement,
  });

  final Product product;
  final int quantity;
  final VoidCallback onTap;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CachedNetworkImage(
                  imageUrl: product.image,
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                  placeholder:
                      (context, url) => Container(
                        width: 80,
                        height: 80,
                        color: Theme.of(context).colorScheme.surfaceVariant,
                        child: Icon(
                          Icons.image,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                  errorWidget:
                      (context, url, error) => Container(
                        width: 80,
                        height: 80,
                        color: Theme.of(context).colorScheme.surfaceVariant,
                        child: Icon(
                          Icons.error,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      product.category,
                      style: TextStyle(
                        fontSize: 14,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '\$${product.price.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  QuantityControl(
                    quantity: quantity,
                    onIncrement: onIncrement,
                    onDecrement: onDecrement,
                    isCompact: true,
                  ),
                  if (quantity > 0) ...[
                    const SizedBox(height: 4),
                    Text(
                      'In Cart',
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
