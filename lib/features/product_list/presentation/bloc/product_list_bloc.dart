import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/get_products.dart';
import '../../../../core/errors/failure.dart';
import 'product_list_event.dart';
import 'product_list_state.dart';

class ProductListBloc extends Bloc<ProductListEvent, ProductListState> {
  ProductListBloc(this._getProducts) : super(ProductListInitial()) {
    on<FetchProducts>(_onFetchProducts);
  }

  final GetProducts _getProducts;

  Future<void> _onFetchProducts(
    FetchProducts event,
    Emitter<ProductListState> emit,
  ) async {
    emit(ProductListLoading());
    try {
      final products = await _getProducts.call();
      emit(ProductListLoaded(products));
    } on Failure catch (failure) {
      emit(ProductListError(failure));
    } catch (e) {
      emit(ProductListError(Failure(e.toString())));
    }
  }

  void fetch() {
    add(FetchProducts());
  }
}

