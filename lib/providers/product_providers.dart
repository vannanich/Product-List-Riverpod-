import 'package:fake_store_app/models/product.dart';
import 'package:fake_store_app/repositories/product_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepository();
});


class ProductsNotifier extends AsyncNotifier<List<Product>> {
  @override
  Future<List<Product>> build() async {
    return _fetchProducts();
  }

  Future<List<Product>> _fetchProducts() {
    final repo = ref.read(productRepositoryProvider);
    return repo.fetchProducts();
  }

  /// Re-fetch products from the API.
  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(_fetchProducts);
  }
}

final productsProvider =
    AsyncNotifierProvider<ProductsNotifier, List<Product>>(
  ProductsNotifier.new,
);

final selectedCategoryProvider = StateProvider<String?>((ref) => null);


final filteredProductsProvider =
    Provider<AsyncValue<List<Product>>>((ref) {
  final productsAsync = ref.watch(productsProvider);
  final category = ref.watch(selectedCategoryProvider);

  return productsAsync.whenData((products) {
    if (category == null) return products;
    return products
        .where((p) => p.category == category)
        .toList();
  });
});

final categoriesProvider = Provider<AsyncValue<List<String>>>((ref) {
  return ref.watch(productsProvider).whenData(
        (products) => products.map((p) => p.category).toSet().toList()..sort(),
      );
});