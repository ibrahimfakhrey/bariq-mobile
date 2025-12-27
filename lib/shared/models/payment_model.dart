class PaymentModel {
  final String id;
  final String referenceNumber;
  final double amount;
  final String status;
  final String? paymentMethod;
  final DateTime createdAt;
  final DateTime? completedAt;
  final List<String>? transactionIds;

  PaymentModel({
    required this.id,
    required this.referenceNumber,
    required this.amount,
    required this.status,
    this.paymentMethod,
    required this.createdAt,
    this.completedAt,
    this.transactionIds,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: json['id']?.toString() ?? '',
      referenceNumber: json['reference_number'] ?? json['referenceNumber'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      status: json['status'] ?? 'pending',
      paymentMethod: json['payment_method'] ?? json['paymentMethod'],
      createdAt: DateTime.parse(json['created_at'] ?? json['createdAt'] ?? DateTime.now().toIso8601String()),
      completedAt: json['completed_at'] != null ? DateTime.parse(json['completed_at']) : null,
      transactionIds: json['transaction_ids'] != null
          ? List<String>.from(json['transaction_ids'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'reference_number': referenceNumber,
      'amount': amount,
      'status': status,
      'payment_method': paymentMethod,
      'created_at': createdAt.toIso8601String(),
      'completed_at': completedAt?.toIso8601String(),
      'transaction_ids': transactionIds,
    };
  }

  bool get isPending => status.toLowerCase() == 'pending';
  bool get isCompleted => status.toLowerCase() == 'completed';
  bool get isFailed => status.toLowerCase() == 'failed';

  String get statusArabic {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'قيد الانتظار';
      case 'completed':
        return 'مكتمل';
      case 'failed':
        return 'فشل';
      default:
        return status;
    }
  }
}
