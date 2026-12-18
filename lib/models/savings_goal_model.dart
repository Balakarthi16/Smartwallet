class SavingsGoalModel {
  final String id;
  final String title;
  final double targetAmount;
  final double currentAmount;
  final DateTime targetDate;
  final String status; // 'active', 'completed'

  SavingsGoalModel({
    required this.id,
    required this.title,
    required this.targetAmount,
    this.currentAmount = 0.0,
    required this.targetDate,
    this.status = 'active',
  });

  double get progress =>
      targetAmount > 0 ? (currentAmount / targetAmount).clamp(0.0, 1.0) : 0.0;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'target_amount': targetAmount,
        'current_amount': currentAmount,
        'target_date': targetDate.toIso8601String(),
        'status': status,
      };

  factory SavingsGoalModel.fromJson(Map<String, dynamic> json) =>
      SavingsGoalModel(
        id: json['id'].toString(),
        title: json['title'] ?? '',
        targetAmount: (json['target_amount'] as num?)?.toDouble() ?? 0.0,
        currentAmount: (json['current_amount'] as num?)?.toDouble() ?? 0.0,
        targetDate: DateTime.tryParse(json['target_date'] ?? '') ??
            DateTime.now().add(const Duration(days: 90)),
        status: json['status'] ?? 'active',
      );
}
