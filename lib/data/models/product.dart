import 'package:hive/hive.dart';

part 'product.g.dart';

@HiveType(typeId: 1)
class Product extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String category;

  @HiveField(2)
  String brandName;

  @HiveField(3)
  String productName;

  @HiveField(4)
  List<String> ingredients;

  @HiveField(5)
  List<String> skinConcerns;

  @HiveField(6)
  String usageFrequency;

  @HiveField(7)
  String notes;

  @HiveField(8)
  DateTime addedAt;

  @HiveField(9)
  bool isFavorite;
  
  @HiveField(10)
  String usageTime; // 'morning', 'night', or 'both'

  Product({
    required this.id,
    required this.category,
    required this.brandName,
    required this.productName,
    required this.ingredients,
    required this.skinConcerns,
    required this.usageFrequency,
    required this.notes,
    required this.addedAt,
    this.isFavorite = false,
    this.usageTime = 'both',
  });

  Product copyWith({
    String? id,
    String? category,
    String? brandName,
    String? productName,
    List<String>? ingredients,
    List<String>? skinConcerns,
    String? usageFrequency,
    String? notes,
    DateTime? addedAt,
    bool? isFavorite,
    String? usageTime,
  }) {
    return Product(
      id: id ?? this.id,
      category: category ?? this.category,
      brandName: brandName ?? this.brandName,
      productName: productName ?? this.productName,
      ingredients: ingredients ?? this.ingredients,
      skinConcerns: skinConcerns ?? this.skinConcerns,
      usageFrequency: usageFrequency ?? this.usageFrequency,
      notes: notes ?? this.notes,
      addedAt: addedAt ?? this.addedAt,
      isFavorite: isFavorite ?? this.isFavorite,
      usageTime: usageTime ?? this.usageTime,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category,
      'brandName': brandName,
      'productName': productName,
      'ingredients': ingredients,
      'skinConcerns': skinConcerns,
      'usageFrequency': usageFrequency,
      'notes': notes,
      'addedAt': addedAt.toIso8601String(),
      'isFavorite': isFavorite,
      'usageTime': usageTime,
    };
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String,
      category: json['category'] as String,
      brandName: json['brandName'] as String,
      productName: json['productName'] as String,
      ingredients: List<String>.from(json['ingredients'] as List),
      skinConcerns: List<String>.from(json['skinConcerns'] as List),
      usageFrequency: json['usageFrequency'] as String,
      notes: json['notes'] as String,
      addedAt: DateTime.parse(json['addedAt'] as String),
      isFavorite: json['isFavorite'] as bool? ?? false,
      usageTime: json['usageTime'] as String? ?? 'both',
    );
  }
}