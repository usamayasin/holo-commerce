import '../../../product_list/domain/entities/product.dart';
import '../../domain/entities/cart_item.dart';

class CartItemModel {
  const CartItemModel({required this.product, required this.quantity});

  final Product product;
  final int quantity;

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      product: Product(
        id: json['product']['id'] as int,
        title: json['product']['title'] as String,
        price: (json['product']['price'] as num).toDouble(),
        description: json['product']['description'] as String,
        category: json['product']['category'] as String,
        image: json['product']['image'] as String,
        rating: ProductRating(
          rate: (json['product']['rating']['rate'] as num).toDouble(),
          count: json['product']['rating']['count'] as int,
        ),
      ),
      quantity: json['quantity'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product': {
        'id': product.id,
        'title': product.title,
        'price': product.price,
        'description': product.description,
        'category': product.category,
        'image': product.image,
        'rating': {'rate': product.rating.rate, 'count': product.rating.count},
      },
      'quantity': quantity,
    };
  }

  CartItem toDomain() {
    return CartItem(product: product, quantity: quantity);
  }

  static CartItemModel fromDomain(CartItem cartItem) {
    return CartItemModel(
      product: cartItem.product,
      quantity: cartItem.quantity,
    );
  }
}
