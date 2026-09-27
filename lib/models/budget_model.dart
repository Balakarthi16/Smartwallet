import 'package:uuid/uuid.dart';

class BudgetModel {
  final String id;
  final String category;
  final double monthlyLimit;
  final int month;
  final int year;

  BudgetModel({
    String? id,
    required this.category,
    required this.monthlyLimit,
    required this.month,
    required this.year,
  }) : id = id ?? const Uuid().v4();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category,
      'monthlyLimit': monthlyLimit,
      'month': month,
      'year': year,
    };
  }

  factory BudgetModel.fromJson(Map<String, dynamic> json) {
    return BudgetModel(
      id: json['id'] as String,
      category: json['category'] as String,
      monthlyLimit: (json['monthlyLimit'] as num).toDouble(),
      month: json['month'] as int,
      year: json['year'] as int,
    );
  }

  BudgetModel copyWith({
    String? id,
    String? category,
    double? monthlyLimit,
    int? month,
    int? year,
  }) {
    return BudgetModel(
      id: id ?? this.id,
      category: category ?? this.category,
      monthlyLimit: monthlyLimit ?? this.monthlyLimit,
      month: month ?? this.month,
      year: year ?? this.year,
    );
  }
}

