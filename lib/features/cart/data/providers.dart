import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/repositories/cart_repository.dart';
import '../data/repositories/cart_repository_impl.dart';
import '../presentation/bloc/cart_bloc.dart';

// SharedPreferences provider
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences must be overridden');
});

// Cart repository provider
final cartRepositoryProvider = Provider<CartRepository>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return CartRepositoryImpl(prefs);
});

// Cart BLoC provider
final cartBlocProvider = Provider<CartBloc>((ref) {
  final repository = ref.watch(cartRepositoryProvider);
  return CartBloc(repository);
});
