import 'package:uuid/uuid.dart';
import '../models/product.dart';
import '../local/hive_service.dart';
import 'routine_repository.dart';

/// Repository for managing products
class ProductRepository {
  final HiveService _hiveService = HiveService();
  final Uuid _uuid = const Uuid();

  /// Get all products
  List<Product> getAllProducts() {
    return _hiveService.productsBox.values.toList();
  }

  /// Get product by ID
  Product? getProductById(String id) {
    return _hiveService.productsBox.get(id);
  }

  /// Get products by category
  List<Product> getProductsByCategory(String category) {
    return getAllProducts()
        .where((p) => p.category == category)
        .toList();
  }
  
  /// Get products by usage time (morning, night, or both)
  List<Product> getProductsByUsageTime(String period) {
    return getAllProducts().where((p) {
      return p.usageTime == 'both' || p.usageTime == period;
    }).toList();
  }

  /// Search products
  List<Product> searchProducts(String query) {
    final lowerQuery = query.toLowerCase();
    return getAllProducts().where((p) {
      return p.productName.toLowerCase().contains(lowerQuery) ||
          p.brandName.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  /// Add new product
  Future<Product> addProduct(Product product) async {
    final newProduct = product.copyWith(id: _uuid.v4());
    await _hiveService.productsBox.put(newProduct.id, newProduct);
    return newProduct;
  }

  /// Update existing product
  Future<void> updateProduct(Product product) async {
    await _hiveService.productsBox.put(product.id, product);
  }

  /// Delete product
  Future<void> deleteProduct(String id) async {
    // Delete the product
    await _hiveService.productsBox.delete(id);
    
    // Remove from all routines
    final routineRepo = RoutineRepository();
    final allRoutines = routineRepo.getAllRoutines();
    
    for (final routine in allRoutines) {
      if (routine.productIds.contains(id)) {
        // Remove product from routine's product list
        final updatedProductIds = routine.productIds.where((pid) => pid != id).toList();
        final updatedCompletedIds = routine.completedProductIds.where((pid) => pid != id).toList();
        
        // Update routine
        final updatedRoutine = routine.copyWith(
          productIds: updatedProductIds,
          completedProductIds: updatedCompletedIds,
          isCompleted: updatedProductIds.isNotEmpty && 
                      updatedCompletedIds.length == updatedProductIds.length,
          completedAt: (updatedProductIds.isNotEmpty && 
                       updatedCompletedIds.length == updatedProductIds.length)
              ? routine.completedAt
              : null,
        );
        
        await routineRepo.updateRoutine(updatedRoutine);
      }
    }
  }

  /// Toggle favorite status
  Future<void> toggleFavorite(String id) async {
    final product = getProductById(id);
    if (product != null) {
      final updated = product.copyWith(isFavorite: !product.isFavorite);
      await updateProduct(updated);
    }
  }

  /// Get favorite products
  List<Product> getFavoriteProducts() {
    return getAllProducts().where((p) => p.isFavorite).toList();
  }

  /// Get product count
  int getProductCount() {
    return _hiveService.productsBox.length;
  }
}