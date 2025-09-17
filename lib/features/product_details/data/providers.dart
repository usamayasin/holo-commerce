import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/usecases/get_product_details.dart';
import '../../product_list/data/providers.dart' as product_list_providers;
import '../presentation/bloc/product_details_bloc.dart';

// Use case providers
final getProductDetailsProvider = Provider<GetProductDetails>((ref) {
  final repository = ref.watch(
    product_list_providers.productRepositoryProvider,
  );
  return GetProductDetails(repository);
});

// BLoC providers
final productDetailsBlocProvider = Provider.family<ProductDetailsBloc, int>((
  ref,
  productId,
) {
  final getProductDetails = ref.watch(getProductDetailsProvider);
  return ProductDetailsBloc(getProductDetails);
});
