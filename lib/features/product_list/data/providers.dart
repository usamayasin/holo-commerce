import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../domain/repositories/product_repository.dart';
import '../domain/usecases/get_products.dart';
import 'datasources/product_remote_data_source.dart';
import 'repositories/product_repository_impl.dart';
import '../presentation/bloc/product_list_bloc.dart';

// Core providers
final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

// Data source providers
final productRemoteDataSourceProvider = Provider<ProductRemoteDataSource>((
  ref,
) {
  final apiClient = ref.watch(apiClientProvider);
  return ProductRemoteDataSourceImpl(apiClient);
});

// Repository providers
final productRepositoryProvider = Provider<ProductRepository>((ref) {
  final remoteDataSource = ref.watch(productRemoteDataSourceProvider);
  return ProductRepositoryImpl(remoteDataSource);
});

// Use case providers
final getProductsProvider = Provider<GetProducts>((ref) {
  final repository = ref.watch(productRepositoryProvider);
  return GetProducts(repository);
});

// BLoC providers
final productListBlocProvider = Provider<ProductListBloc>((ref) {
  final getProducts = ref.watch(getProductsProvider);
  return ProductListBloc(getProducts);
});

