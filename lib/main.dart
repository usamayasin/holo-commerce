import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:provider/provider.dart' as provider;
import 'package:shared_preferences/shared_preferences.dart';

import 'core/network/api_client.dart';
import 'features/product_list/data/datasources/product_remote_data_source.dart';
import 'features/product_list/data/datasources/product_local_data_source.dart';
import 'features/product_list/data/repositories/product_repository_impl.dart';
import 'features/product_list/domain/usecases/get_products.dart';
import 'features/product_list/presentation/bloc/product_list_bloc.dart';
import 'features/product_list/presentation/screens/product_list_screen.dart';
import 'features/product_details/domain/usecases/get_product_details.dart';
import 'features/product_details/presentation/bloc/product_details_bloc.dart';
import 'features/product_list/presentation/screens/product_details_screen.dart';
import 'features/cart/data/providers.dart';
import 'features/cart/presentation/bloc/cart_bloc.dart';
import 'features/cart/data/repositories/cart_repository_impl.dart';
import 'features/cart/presentation/screens/cart_screen.dart';
import 'features/order_success/presentation/screens/order_success_screen.dart';
import 'core/theme/theme_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Add a small delay to ensure proper initialization
    await Future.delayed(const Duration(milliseconds: 100));
    final prefs = await SharedPreferences.getInstance();
    runApp(MainApp(prefs: prefs));
  } catch (e) {
    // Fallback if SharedPreferences fails to initialize
    print('Error initializing SharedPreferences: $e');
    runApp(const ErrorApp());
  }
}

class MainApp extends StatelessWidget {
  const MainApp({super.key, required this.prefs});

  final SharedPreferences prefs;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: provider.ChangeNotifierProvider(
        create: (context) => ThemeService(prefs),
        child: provider.Consumer<ThemeService>(
          builder: (context, themeService, child) {
            return MultiBlocProvider(
              providers: [
                BlocProvider(
                  create: (context) {
                    // Create the repository manually since we can't use ref here
                    final apiClient = ApiClient();
                    final remoteDataSource = ProductRemoteDataSourceImpl(
                      apiClient,
                    );
                    final localDataSource = ProductLocalDataSourceImpl(prefs);
                    final repository = ProductRepositoryImpl(
                      remoteDataSource,
                      localDataSource,
                    );
                    final getProducts = GetProducts(repository);
                    return ProductListBloc(getProducts);
                  },
                ),
                BlocProvider(
                  create: (context) {
                    final apiClient = ApiClient();
                    final remoteDataSource = ProductRemoteDataSourceImpl(
                      apiClient,
                    );
                    final localDataSource = ProductLocalDataSourceImpl(prefs);
                    final repository = ProductRepositoryImpl(
                      remoteDataSource,
                      localDataSource,
                    );
                    final getProductDetails = GetProductDetails(repository);
                    return ProductDetailsBloc(getProductDetails);
                  },
                ),
                BlocProvider(
                  create: (context) => CartBloc(CartRepositoryImpl(prefs)),
                ),
              ],
              child: MaterialApp(
                title: 'Holo Commerce',
                theme: AppThemes.lightTheme,
                darkTheme: AppThemes.darkTheme,
                themeMode: themeService.themeMode,
                initialRoute: '/splash',
                onGenerateRoute: _generateRoute,
              ),
            );
          },
        ),
      ),
    );
  }
}

// Route generation function
Route<dynamic> _generateRoute(RouteSettings settings) {
  switch (settings.name) {
    case '/splash':
      return MaterialPageRoute(
        builder:
            (context) => SplashScreen(
              onInitializationComplete: () {
                Navigator.of(context).pushReplacementNamed('/products');
              },
            ),
      );
    case '/products':
      return MaterialPageRoute(builder: (context) => const ProductListScreen());
    case '/details':
      final args = settings.arguments as Map<String, dynamic>?;
      final productId = args?['id'] as int?;
      if (productId == null) {
        return MaterialPageRoute(
          builder: (context) => const ProductListScreen(),
        );
      }
      return MaterialPageRoute(
        builder: (context) => ProductDetailsScreen(productId: productId),
      );
    case '/cart':
      return MaterialPageRoute(builder: (context) => const CartScreen());
    case '/order-success':
      return MaterialPageRoute(
        builder: (context) => const OrderSuccessScreen(),
      );
    default:
      return MaterialPageRoute(builder: (context) => const ProductListScreen());
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onInitializationComplete});

  final VoidCallback onInitializationComplete;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    // Wait for a bit to ensure everything is initialized
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      widget.onInitializationComplete();
      Navigator.of(context).pushReplacementNamed('/products');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue[600],
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.shopping_bag, size: 80, color: Colors.white),
            const SizedBox(height: 24),
            const Text(
              'Holo Commerce',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your Shopping Destination',
              style: TextStyle(fontSize: 16, color: Colors.white70),
            ),
            const SizedBox(height: 40),
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

class ErrorApp extends StatelessWidget {
  const ErrorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              const Text(
                'App Initialization Error',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Please restart the app',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
