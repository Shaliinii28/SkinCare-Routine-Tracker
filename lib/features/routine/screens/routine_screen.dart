import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../data/models/routine.dart';
import '../../../data/models/product.dart';
import '../../../data/repositories/routine_repository.dart';
import '../../../data/repositories/product_repository.dart';
import '../../products/screens/add_product_screen.dart';

/// Routine tracking screen - FIXED VERSION
class RoutineScreen extends StatefulWidget {
  final String period;

  const RoutineScreen({super.key, required this.period});

  @override
  State<RoutineScreen> createState() => _RoutineScreenState();
}

class _RoutineScreenState extends State<RoutineScreen> {
  final RoutineRepository _routineRepo = RoutineRepository();
  final ProductRepository _productRepo = ProductRepository();
  late ConfettiController _confettiController;
  Routine? _routine;
  List<Product> _availableProducts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
    _loadRoutine();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  Future<void> _loadRoutine() async {
    setState(() => _isLoading = true);
    
    // Get products for this specific period
    final products = _productRepo.getProductsByUsageTime(widget.period);
    
    // Get or create today's routine for this period
    final routine = await _routineRepo.getOrCreateRoutine(
      DateTime.now(),
      widget.period,
    );
    
    // Add products to routine if not already added
    for (var product in products) {
      await _routineRepo.addProductToRoutine(routine.id, product.id);
    }
    
    // Reload routine to get updated product list
    final updatedRoutine = _routineRepo.getRoutineById(routine.id);

    setState(() {
      _routine = updatedRoutine;
      _availableProducts = products;
      _isLoading = false;
    });
  }

  Future<void> _toggleProduct(String productId) async {
    if (_routine == null) return;

    await _routineRepo.toggleProductCompletion(_routine!.id, productId);
    
    // Reload routine
    final updatedRoutine = _routineRepo.getRoutineById(_routine!.id);
    setState(() {
      _routine = updatedRoutine;
    });

    // Check if completed
    if (_routine!.isCompleted && _routine!.productIds.isNotEmpty) {
      _confettiController.play();
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          _showCompletionDialog();
        }
      });
    }
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false, // Prevent dismissing by tapping outside
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          '🎉 Routine Completed!',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 24),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppStrings.affirmations[DateTime.now().second % AppStrings.affirmations.length],
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(); // Close dialog
                if (mounted) {
                  Navigator.of(context).pop(); // Go back to dashboard
                }
              },
              child: const Text('Continue'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.period == 'morning'
        ? AppStrings.morningRoutine
        : AppStrings.nightRoutine;

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddProductScreen(defaultUsageTime: widget.period),
                ),
              );
              _loadRoutine();
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                _routine == null || _availableProducts.isEmpty
                    ? _buildEmptyState()
                    : _buildRoutineList(),
                Align(
                  alignment: Alignment.topCenter,
                  child: ConfettiWidget(
                    confettiController: _confettiController,
                    blastDirectionality: BlastDirectionality.explosive,
                    particleDrag: 0.05,
                    emissionFrequency: 0.05,
                    numberOfParticles: 50,
                    gravity: 0.05,
                    colors: const [
                      AppColors.primaryPink,
                      AppColors.secondaryLavender,
                      AppColors.accentMint,
                      AppColors.skyBlue,
                    ],
                  ),
                ),
              ],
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
            Icon(
              widget.period == 'morning' ? Icons.wb_sunny_rounded : Icons.nightlight_round,
              size: 80,
              color: AppColors.textHint,
            ),
            const SizedBox(height: 16),
            Text(
              'No ${widget.period} products yet',
              style: Theme.of(context).textTheme.displaySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Add products and select "${widget.period}" as usage time',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddProductScreen(defaultUsageTime: widget.period),
                  ),
                );
                _loadRoutine();
              },
              icon: const Icon(Icons.add_rounded),
              label: const Text(AppStrings.addProduct),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoutineList() {
    // Get actual product objects for display
    final routineProducts = _routine!.productIds
        .map((id) => _productRepo.getProductById(id))
        .where((p) => p != null)
        .cast<Product>()
        .toList();

    return Column(
      children: [
        // Progress Header
        Container(
          padding: const EdgeInsets.all(20),
          color: Colors.white,
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Progress',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${_routine!.completedProductIds.length}/${_routine!.productIds.length} products',
                          style: Theme.of(context).textTheme.displaySmall,
                        ),
                      ],
                    ),
                  ),
                  CircularProgressIndicator(
                    value: _routine!.completionProgress,
                    backgroundColor: AppColors.textHint.withOpacity(0.2),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.primaryPink,
                    ),
                    strokeWidth: 8,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: _routine!.completionProgress,
                backgroundColor: AppColors.textHint.withOpacity(0.2),
                valueColor: const AlwaysStoppedAnimation<Color>(
                  AppColors.primaryPink,
                ),
                borderRadius: BorderRadius.circular(8),
                minHeight: 8,
              ),
            ],
          ),
        ),

        // Product List
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: routineProducts.length,
            itemBuilder: (context, index) {
              final product = routineProducts[index];
              final isCompleted =
                  _routine!.completedProductIds.contains(product.id);

              return _buildProductTile(product, isCompleted);
            },
          ),
        ),

        // Complete Button
        if (!_routine!.isCompleted && _routine!.productIds.isNotEmpty)
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: ElevatedButton(
                onPressed: _routine!.completedProductIds.isEmpty
                    ? null
                    : () async {
                        await _routineRepo.completeRoutine(_routine!.id);
                        final updatedRoutine = _routineRepo.getRoutineById(_routine!.id);
                        setState(() {
                          _routine = updatedRoutine;
                        });
                        _confettiController.play();
                        Future.delayed(const Duration(milliseconds: 500), () {
                          if (mounted) {
                            _showCompletionDialog();
                          }
                        });
                      },
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 56),
                ),
                child: const Text(AppStrings.completeRoutine),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildProductTile(Product product, bool isCompleted) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: CheckboxListTile(
        value: isCompleted,
        onChanged: (_) => _toggleProduct(product.id),
        title: Text(
          product.productName,
          style: TextStyle(
            decoration: isCompleted ? TextDecoration.lineThrough : null,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          '${product.brandName} • ${product.category}',
          style: TextStyle(
            decoration: isCompleted ? TextDecoration.lineThrough : null,
          ),
        ),
        secondary: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _getCategoryColor(product.category).withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            _getCategoryIcon(product.category),
            color: _getCategoryColor(product.category),
          ),
        ),
        activeColor: AppColors.success,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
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
      default:
        return AppColors.textSecondary;
    }
  }
}