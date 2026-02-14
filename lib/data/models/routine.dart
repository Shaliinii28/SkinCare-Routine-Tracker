import 'package:hive/hive.dart';

part 'routine.g.dart';

@HiveType(typeId: 2)
class Routine extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  DateTime date;

  @HiveField(2)
  String period; // 'morning' or 'night'

  @HiveField(3)
  List<String> productIds;

  @HiveField(4)
  List<String> completedProductIds;

  @HiveField(5)
  bool isCompleted;

  @HiveField(6)
  DateTime? completedAt;

  @HiveField(7)
  String notes;

  Routine({
    required this.id,
    required this.date,
    required this.period,
    required this.productIds,
    List<String>? completedProductIds,
    this.isCompleted = false,
    this.completedAt,
    this.notes = '',
  }) : completedProductIds = completedProductIds ?? [];

  Routine copyWith({
    String? id,
    DateTime? date,
    String? period,
    List<String>? productIds,
    List<String>? completedProductIds,
    bool? isCompleted,
    DateTime? completedAt,
    String? notes,
  }) {
    return Routine(
      id: id ?? this.id,
      date: date ?? this.date,
      period: period ?? this.period,
      productIds: productIds ?? this.productIds,
      completedProductIds: completedProductIds ?? this.completedProductIds,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'period': period,
      'productIds': productIds,
      'completedProductIds': completedProductIds,
      'isCompleted': isCompleted,
      'completedAt': completedAt?.toIso8601String(),
      'notes': notes,
    };
  }

  factory Routine.fromJson(Map<String, dynamic> json) {
    return Routine(
      id: json['id'] as String,
      date: DateTime.parse(json['date'] as String),
      period: json['period'] as String,
      productIds: List<String>.from(json['productIds'] as List),
      completedProductIds: List<String>.from(json['completedProductIds'] as List),
      isCompleted: json['isCompleted'] as bool,
      completedAt: json['completedAt'] != null 
          ? DateTime.parse(json['completedAt'] as String)
          : null,
      notes: json['notes'] as String? ?? '',
    );
  }

  double get completionProgress {
    if (productIds.isEmpty) return 0.0;
    return completedProductIds.length / productIds.length;
  }
}