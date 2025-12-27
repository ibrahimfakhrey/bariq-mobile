class CreditModel {
  final double creditLimit;
  final double usedAmount;
  final double availableCredit;
  final double dueAmount;
  final String healthStatus;
  final int healthScore;
  final DateTime? nextPaymentDate;
  final double? nextPaymentAmount;

  CreditModel({
    required this.creditLimit,
    required this.usedAmount,
    required this.availableCredit,
    required this.dueAmount,
    this.healthStatus = 'excellent',
    this.healthScore = 100,
    this.nextPaymentDate,
    this.nextPaymentAmount,
  });

  factory CreditModel.fromJson(Map<String, dynamic> json) {
    return CreditModel(
      creditLimit: (json['credit_limit'] ?? json['creditLimit'] ?? 0).toDouble(),
      usedAmount: (json['used_amount'] ?? json['usedAmount'] ?? 0).toDouble(),
      availableCredit: (json['available_credit'] ?? json['availableCredit'] ?? 0).toDouble(),
      dueAmount: (json['due_amount'] ?? json['dueAmount'] ?? 0).toDouble(),
      healthStatus: json['health_status'] ?? json['healthStatus'] ?? 'excellent',
      healthScore: json['health_score'] ?? json['healthScore'] ?? 100,
      nextPaymentDate: json['next_payment_date'] != null
          ? DateTime.parse(json['next_payment_date'])
          : null,
      nextPaymentAmount: json['next_payment_amount']?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'credit_limit': creditLimit,
      'used_amount': usedAmount,
      'available_credit': availableCredit,
      'due_amount': dueAmount,
      'health_status': healthStatus,
      'health_score': healthScore,
      'next_payment_date': nextPaymentDate?.toIso8601String(),
      'next_payment_amount': nextPaymentAmount,
    };
  }

  double get usagePercentage {
    if (creditLimit == 0) return 0;
    return (usedAmount / creditLimit) * 100;
  }

  int get daysUntilNextPayment {
    if (nextPaymentDate == null) return 0;
    return nextPaymentDate!.difference(DateTime.now()).inDays;
  }

  String get healthStatusArabic {
    switch (healthStatus.toLowerCase()) {
      case 'excellent':
        return 'ممتاز';
      case 'good':
        return 'جيد';
      case 'fair':
        return 'متوسط';
      case 'poor':
        return 'ضعيف';
      default:
        return 'غير معروف';
    }
  }

  int get healthStars {
    switch (healthStatus.toLowerCase()) {
      case 'excellent':
        return 5;
      case 'good':
        return 4;
      case 'fair':
        return 3;
      case 'poor':
        return 2;
      default:
        return 1;
    }
  }
}
