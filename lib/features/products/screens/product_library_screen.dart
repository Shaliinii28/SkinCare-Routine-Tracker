import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../data/models/product.dart';
import '../../../data/repositories/product_repository.dart';
import 'add_product_screen.dart';

/// Product library screen
class ProductLibraryScreen extends StatefulWidget {
  const ProductLibraryScreen({super.key});

  @override
  State<ProductLibraryScreen> createState() => _ProductLibraryScreenState();
}

class _ProductLibraryScreenState extends State<ProductLibraryScreen> {
  final ProductRepository _productRepo = ProductRepository();
  List<Product> _products = [];
  List<Product> _filteredProducts = [];
  String _searchQuery = '';
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  void _loadProducts() {
    setState(() {
      _products = _productRepo.getAllProducts();
      _applyFilters();
    });
  }

  void _applyFilters() {
    _filteredProducts = _products.where((product) {
      final matchesSearch = product.productName
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          product.brandName.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesCategory =
          _selectedCategory == 'All' || product.category == _selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.productLibrary),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(120),
          child: Column(
            children: [
              // Search Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: AppStrings.searchProducts,
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () {
                              setState(() {
                                _searchQuery = '';
                                _applyFilters();
                              });
                            },
                          )
                        : null,
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                      _applyFilters();
                    });
                  },
                ),
              ),
              const SizedBox(height: 12),

              // Category Filter
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    _buildCategoryChip('All'),
                    ...AppStrings.categories.map((cat) => _buildCategoryChip(cat)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
      body: _filteredProducts.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: _filteredProducts.length,
              itemBuilder: (context, index) {
                return _buildProductCard(_filteredProducts[index]);
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddProductScreen()),
          );
          _loadProducts();
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text(AppStrings.addProduct),
        backgroundColor: AppColors.primaryPink,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildCategoryChip(String category) {
    final isSelected = _selectedCategory == category;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(category),
        selected: isSelected,
        onSelected: (selected) {
          setState(() {
            _selectedCategory = category;
            _applyFilters();
          });
        },
        backgroundColor: Colors.white,
        selectedColor: AppColors.primaryPink.withOpacity(0.2),
        checkmarkColor: AppColors.primaryPink,
        labelStyle: TextStyle(
          color: isSelected ? AppColors.primaryPink : AppColors.textPrimary,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isSelected ? AppColors.primaryPink : AppColors.textHint.withOpacity(0.3),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.shopping_bag_outlined,
              size: 80,
              color: AppColors.textHint,
            ),
            const SizedBox(height: 16),
            Text(
              _searchQuery.isEmpty && _selectedCategory == 'All'
                  ? 'No products yet'
                  : 'No products found',
              style: Theme.of(context).textTheme.displaySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              _searchQuery.isEmpty && _selectedCategory == 'All'
                  ? 'Add your first product to get started'
                  : 'Try adjusting your filters',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: _getCategoryColor(product.category).withOpacity(0.2),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(
            _getCategoryIcon(product.category),
            color: _getCategoryColor(product.category),
            size: 28,
          ),
        ),
        title: Text(
          product.productName,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(product.brandName),
            const SizedBox(height: 4),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                _buildTag(product.category, _getCategoryColor(product.category)),
                if (product.isFavorite)
                  const Icon(Icons.favorite, size: 16, color: Colors.red),
              ],
            ),
          ],
        ),
        trailing: PopupMenuButton(
          icon: const Icon(Icons.more_vert_rounded),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          itemBuilder: (context) => [
            PopupMenuItem(
              child: const Row(
                children: [
                  Icon(Icons.edit_rounded),
                  SizedBox(width: 8),
                  Text('Edit'),
                ],
              ),
              onTap: () {
                Future.delayed(Duration.zero, () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddProductScreen(product: product),
                    ),
                  );
                  _loadProducts();
                });
              },
            ),
            PopupMenuItem(
              child: Row(
                children: [
                  Icon(
                    product.isFavorite ? Icons.favorite : Icons.favorite_border,
                  ),
                  const SizedBox(width: 8),
                  Text(product.isFavorite ? 'Unfavorite' : 'Favorite'),
                ],
              ),
              onTap: () async {
                await _productRepo.toggleFavorite(product.id);
                _loadProducts();
              },
            ),
            PopupMenuItem(
              child: const Row(
                children: [
                  Icon(Icons.delete_rounded, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Delete', style: TextStyle(color: Colors.red)),
                ],
              ),
              onTap: () {
                Future.delayed(Duration.zero, () {
                  _showDeleteDialog(product);
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  void _showDeleteDialog(Product product) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Delete Product'),
        content: Text('Are you sure you want to delete ${product.productName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await _productRepo.deleteProduct(product.id);
              if (mounted) {
                Navigator.pop(context);
                _loadProducts();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'cleanser':
        return Icons.water_drop_rounded;
      case 'toner':
        return Icons.opacity_rounded;
      case 'serum':
        return Icons.science_rounded;
      case 'moisturizer':
        return Icons.healing_rounded;
      case 'sunscreen':
        return Icons.wb_sunny_rounded;
      case 'mask':
        return Icons.face_rounded;
      case 'exfoliant':
        return Icons.auto_awesome_rounded;
      case 'active':
        return Icons.flash_on_rounded;
      case 'treatment':
        return Icons.medical_services_rounded;
      default:
        return Icons.shopping_bag_rounded;
    }
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'cleanser':
        return AppColors.skyBlue;
      case 'toner':
        return AppColors.accentMint;
      case 'serum':
        return AppColors.secondaryLavender;
      case 'moisturizer':
        return AppColors.primaryPink;
      case 'sunscreen':
        return AppColors.lemonYellow;
      case 'mask':
        return AppColors.softPeach;
      case 'exfoliant':
        return AppColors.conditionGlow;
      case 'active':
        return AppColors.warning;
      case 'treatment':
        return AppColors.conditionRed;
      default:
        return AppColors.textSecondary;
    }
  }
}