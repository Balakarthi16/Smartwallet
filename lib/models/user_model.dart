class UserModel {
  final String id;
  final String fullName;
  final String email;
  final double monthlyIncome;
  final String currencySymbol;
  final DateTime joinedDate;

  UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    this.monthlyIncome = 40000.0,
    this.currencySymbol = '₹',
    DateTime? joinedDate,
  }) : joinedDate = joinedDate ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'email': email,
      'monthlyIncome': monthlyIncome,
      'currencySymbol': currencySymbol,
      'joinedDate': joinedDate.toIso8601String(),
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      fullName: json['fullName'] as String,
      email: json['email'] as String,
      monthlyIncome: (json['monthlyIncome'] as num?)?.toDouble() ?? 40000.0,
      currencySymbol: (json['currencySymbol'] as String?) ?? '₹',
      joinedDate: json['joinedDate'] != null
          ? DateTime.parse(json['joinedDate'] as String)
          : DateTime.now(),
    );
  }

  UserModel copyWith({
    String? id,
    String? fullName,
    String? email,
    double? monthlyIncome,
    String? currencySymbol,
    DateTime? joinedDate,
  }) {
    return UserModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      monthlyIncome: monthlyIncome ?? this.monthlyIncome,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      joinedDate: joinedDate ?? this.joinedDate,
    );
  }
}

