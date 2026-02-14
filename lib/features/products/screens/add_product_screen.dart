import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../data/models/product.dart';
import '../../../data/repositories/product_repository.dart';

/// Add or edit product screen - UPDATED with usage time selector
class AddProductScreen extends StatefulWidget {
  final Product? product;
  final String? defaultUsageTime;

  const AddProductScreen({
    super.key, 
    this.product,
    this.defaultUsageTime,
  });

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final ProductRepository _productRepo = ProductRepository();

  late TextEditingController _productNameController;
  late TextEditingController _brandNameController;
  late TextEditingController _notesController;
  late TextEditingController _ingredientController;

  String _selectedCategory = AppStrings.catCleanser;
  String _selectedFrequency = AppStrings.freqDaily;
  String _selectedUsageTime = 'both'; // NEW: morning, night, or both
  List<String> _selectedConcerns = [];
  List<String> _ingredients = [];
  bool _isProductNameValid = false;

  @override
  void initState() {
    super.initState();
    _productNameController = TextEditingController(text: widget.product?.productName ?? '');
    _brandNameController = TextEditingController(text: widget.product?.brandName ?? '');
    _notesController = TextEditingController(text: widget.product?.notes ?? '');
    _ingredientController = TextEditingController();
    
    // Add listener to product name
    _productNameController.addListener(_validateProductName);
    _isProductNameValid = _productNameController.text.trim().isNotEmpty;

    if (widget.product != null) {
      _selectedCategory = widget.product!.category;
      _selectedFrequency = widget.product!.usageFrequency;
      _selectedUsageTime = widget.product!.usageTime;
      _selectedConcerns = List.from(widget.product!.skinConcerns);
      _ingredients = List.from(widget.product!.ingredients);
    } else {
      // Set default usage time from parameter or 'both'
      _selectedUsageTime = widget.defaultUsageTime ?? 'both';
    }
  }

  @override
  void dispose() {
    _productNameController.removeListener(_validateProductName);
    _productNameController.dispose();
    _brandNameController.dispose();
    _notesController.dispose();
    _ingredientController.dispose();
    super.dispose();
  }
  
  void _validateProductName() {
    setState(() {
      _isProductNameValid = _productNameController.text.trim().isNotEmpty;
    });
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    final product = Product(
      id: widget.product?.id ?? '',
      category: _selectedCategory,
      brandName: _brandNameController.text.trim(),
      productName: _productNameController.text.trim(),
      ingredients: _ingredients,
      skinConcerns: _selectedConcerns,
      usageFrequency: _selectedFrequency,
      notes: _notesController.text.trim(),
      addedAt: widget.product?.addedAt ?? DateTime.now(),
      isFavorite: widget.product?.isFavorite ?? false,
      usageTime: _selectedUsageTime, // NEW
    );

    if (widget.product == null) {
      await _productRepo.addProduct(product);
    } else {
      await _productRepo.updateProduct(product);
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.product != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? AppStrings.editProduct : AppStrings.addNewProduct),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Product Name
            TextFormField(
              controller: _productNameController,
              decoration: const InputDecoration(
                labelText: AppStrings.productName,
                hintText: 'e.g., Hydrating Cleanser',
                prefixIcon: Icon(Icons.shopping_bag_rounded),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return AppStrings.requiredField;
                }
                return null;
              },
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 16),

            // Brand Name
            TextFormField(
              controller: _brandNameController,
              decoration: const InputDecoration(
                labelText: AppStrings.brandName,
                hintText: 'e.g., CeraVe',
                prefixIcon: Icon(Icons.business_rounded),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return AppStrings.requiredField;
                }
                return null;
              },
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 16),

            // Category
            DropdownButtonFormField<String>(
              value: _selectedCategory,
              decoration: const InputDecoration(
                labelText: AppStrings.category,
                prefixIcon: Icon(Icons.category_rounded),
              ),
              items: AppStrings.categories.map((category) {
                return DropdownMenuItem(
                  value: category,
                  child: Text(category),
                );
              }).toList(),
              onChanged: (value) {
                setState(() => _selectedCategory = value!);
              },
            ),
            const SizedBox(height: 16),

            // Usage Frequency
            DropdownButtonFormField<String>(
              value: _selectedFrequency,
              decoration: const InputDecoration(
                labelText: AppStrings.usageFrequency,
                prefixIcon: Icon(Icons.schedule_rounded),
              ),
              items: AppStrings.usageFrequencies.map((freq) {
                return DropdownMenuItem(
                  value: freq,
                  child: Text(freq),
                );
              }).toList(),
              onChanged: (value) {
                setState(() => _selectedFrequency = value!);
              },
            ),
            const SizedBox(height: 16),

            // Usage Time (NEW)
            DropdownButtonFormField<String>(
              value: _selectedUsageTime,
              decoration: const InputDecoration(
                labelText: 'Usage Time',
                hintText: 'When do you use this product?',
                prefixIcon: Icon(Icons.access_time_rounded),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'morning',
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.wb_sunny_rounded, size: 16, color: AppColors.lemonYellow),
                      SizedBox(width: 4),
                      Text('Morning', style: TextStyle(fontSize: 13)),
                    ],
                  ),
                ),
                DropdownMenuItem(
                  value: 'night',
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.nightlight_round, size: 16, color: AppColors.secondaryLavender),
                      SizedBox(width: 4),
                      Text('Night', style: TextStyle(fontSize: 13)),
                    ],
                  ),
                ),
                DropdownMenuItem(
                  value: 'both',
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.all_inclusive_rounded, size: 16, color: AppColors.primaryPink),
                      SizedBox(width: 4),
                      Text('Both', style: TextStyle(fontSize: 13)),
                    ],
                  ),
                ),
              ],
              onChanged: (value) {
                setState(() => _selectedUsageTime = value!);
              },
            ),
            const SizedBox(height: 24),

            // Skin Concerns
            Row(
              children: [
                Text(
                  AppStrings.skinConcerns,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(width: 8),
                Tooltip(
                  message: 'Select which skin concerns this product helps with. '
                      'This helps you find products for specific issues later.',
                  child: Icon(
                    Icons.info_outline_rounded,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AppStrings.skinConcernsList.map((concern) {
                final isSelected = _selectedConcerns.contains(concern);
                return FilterChip(
                  label: Text(concern, style: const TextStyle(fontSize: 13)),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedConcerns.add(concern);
                      } else {
                        _selectedConcerns.remove(concern);
                      }
                    });
                  },
                  backgroundColor: Colors.white,
                  selectedColor: AppColors.primaryPink.withOpacity(0.2),
                  checkmarkColor: AppColors.primaryPink,
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // Ingredients
            Row(
              children: [
                Text(
                  AppStrings.ingredients,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(width: 8),
                Tooltip(
                  message: 'Add key ingredients in this product. '
                      'Helpful for tracking what works for your skin and avoiding allergens.',
                  child: Icon(
                    Icons.info_outline_rounded,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ingredientController,
                    decoration: const InputDecoration(
                      hintText: 'Add ingredient',
                      prefixIcon: Icon(Icons.science_rounded),
                    ),
                    textCapitalization: TextCapitalization.words,
                    onSubmitted: (value) {
                      if (value.trim().isNotEmpty) {
                        setState(() {
                          _ingredients.add(value.trim());
                          _ingredientController.clear();
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: () {
                    if (_ingredientController.text.trim().isNotEmpty) {
                      setState(() {
                        _ingredients.add(_ingredientController.text.trim());
                        _ingredientController.clear();
                      });
                    }
                  },
                  icon: const Icon(Icons.add_rounded),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.primaryPink,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_ingredients.isNotEmpty)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _ingredients.map((ingredient) {
                  return Chip(
                    label: Text(ingredient),
                    onDeleted: () {
                      setState(() {
                        _ingredients.remove(ingredient);
                      });
                    },
                    backgroundColor: AppColors.accentMint.withOpacity(0.2),
                    deleteIconColor: AppColors.textPrimary,
                  );
                }).toList(),
              ),
            const SizedBox(height: 24),

            // Notes
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: AppStrings.notes,
                hintText: 'Any additional notes...',
                prefixIcon: Icon(Icons.notes_rounded),
                alignLabelWithHint: true,
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 32),

            // Save Button
            ElevatedButton.icon(
              onPressed: _isProductNameValid ? _saveProduct : null,
              icon: const Icon(Icons.check_rounded),
              label: const Text(AppStrings.saveProduct),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 56),
              ),
            ),
            const SizedBox(height: 16),

            // Cancel Button
            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 56),
                side: const BorderSide(color: AppColors.textHint),
              ),
              child: const Text(AppStrings.cancel),
            ),
            const SizedBox(height: 40), // Extra padding at bottom
          ],
        ),
      ),
    );
  }
}