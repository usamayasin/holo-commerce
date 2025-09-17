import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/get_product_details.dart';
import '../../../../core/errors/failure.dart';
import 'product_details_event.dart';
import 'product_details_state.dart';

class ProductDetailsBloc
    extends Bloc<ProductDetailsEvent, ProductDetailsState> {
  ProductDetailsBloc(this._getProductDetails) : super(ProductDetailsInitial()) {
    on<FetchProductDetails>(_onFetchProductDetails);
  }

  final GetProductDetails _getProductDetails;

  Future<void> _onFetchProductDetails(
    FetchProductDetails event,
    Emitter<ProductDetailsState> emit,
  ) async {
    emit(ProductDetailsLoading());
    try {
      print('Fetching product details for ID: ${event.id}');
      final product = await _getProductDetails.call(event.id);
      print('Fetched product: ${product.title}');
      emit(ProductDetailsLoaded(product));
    } on Failure catch (failure) {
      print('Failure: ${failure.message}');
      emit(ProductDetailsError(failure));
    } catch (e) {
      print('Unexpected error: $e');
      emit(ProductDetailsError(Failure(e.toString())));
    }
  }

  void fetchProductDetails(int id) {
    add(FetchProductDetails(id));
  }
}
