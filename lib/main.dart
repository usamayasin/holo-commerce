import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/network/api_client.dart';
import 'features/product_list/data/datasources/product_remote_data_source.dart';
import 'features/product_list/data/repositories/product_repository_impl.dart';
import 'features/product_list/domain/usecases/get_products.dart';
import 'features/product_list/presentation/bloc/product_list_bloc.dart';
import 'features/product_list/presentation/screens/product_list_screen.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      child: BlocProvider(
        create:
            (context) => ProductListBloc(
              GetProducts(
                ProductRepositoryImpl(ProductRemoteDataSourceImpl(ApiClient())),
              ),
            ),
        child: const MaterialApp(home: ProductListScreen()),
      ),
    );
  }
}
