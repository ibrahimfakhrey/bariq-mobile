import '../widgets/status_badge.dart';

class TransactionModel {
  final String id;
  final String referenceNumber;
  final String merchantName;
  final String? merchantNameEn;
  final String? merchantLogo;
  final String? branchName;
  final double amount;
  final double? discount;
  final double totalAmount;
  final String status;
  final DateTime createdAt;
  final DateTime? dueDate;
  final DateTime? completedAt;
  final List<TransactionItem>? items;

  TransactionModel({
    required this.id,
    required this.referenceNumber,
    required this.merchantName,
    this.merchantNameEn,
    this.merchantLogo,
    this.branchName,
    required this.amount,
    this.discount,
    required this.totalAmount,
    required this.status,
    required this.createdAt,
    this.dueDate,
    this.completedAt,
    this.items,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id']?.toString() ?? '',
      referenceNumber: json['reference_number'] ?? json['referenceNumber'] ?? '',
      merchantName: json['merchant_name'] ?? json['merchantName'] ?? '',
      merchantNameEn: json['merchant_name_en'] ?? json['merchantNameEn'],
      merchantLogo: json['merchant_logo'] ?? json['merchantLogo'],
      branchName: json['branch_name'] ?? json['branchName'],
      amount: (json['amount'] ?? 0).toDouble(),
      discount: json['discount']?.toDouble(),
      totalAmount: (json['total_amount'] ?? json['totalAmount'] ?? json['amount'] ?? 0).toDouble(),
      status: json['status'] ?? 'pending',
      createdAt: DateTime.parse(json['created_at'] ?? json['createdAt'] ?? DateTime.now().toIso8601String()),
      dueDate: json['due_date'] != null ? DateTime.parse(json['due_date']) : null,
      completedAt: json['completed_at'] != null ? DateTime.parse(json['completed_at']) : null,
      items: json['items'] != null
          ? (json['items'] as List).map((e) => TransactionItem.fromJson(e)).toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'reference_number': referenceNumber,
      'merchant_name': merchantName,
      'merchant_name_en': merchantNameEn,
      'merchant_logo': merchantLogo,
      'branch_name': branchName,
      'amount': amount,
      'discount': discount,
      'total_amount': totalAmount,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'due_date': dueDate?.toIso8601String(),
      'completed_at': completedAt?.toIso8601String(),
      'items': items?.map((e) => e.toJson()).toList(),
    };
  }

  TransactionStatus get transactionStatus {
    switch (status.toLowerCase()) {
      case 'pending':
        return TransactionStatus.pending;
      case 'confirmed':
        return TransactionStatus.confirmed;
      case 'completed':
        return TransactionStatus.completed;
      case 'cancelled':
        return TransactionStatus.cancelled;
      case 'overdue':
        return TransactionStatus.overdue;
      default:
        return TransactionStatus.pending;
    }
  }

  bool get isPending => status.toLowerCase() == 'pending';
  bool get isConfirmed => status.toLowerCase() == 'confirmed';
  bool get isCompleted => status.toLowerCase() == 'completed';
  bool get isCancelled => status.toLowerCase() == 'cancelled';
  bool get isOverdue => status.toLowerCase() == 'overdue';

  bool get canConfirm => isPending;
  bool get canReject => isPending;
  bool get canPay => isConfirmed;
}

class TransactionItem {
  final String name;
  final int quantity;
  final double price;
  final double total;

  TransactionItem({
    required this.name,
    required this.quantity,
    required this.price,
    required this.total,
  });

  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    return TransactionItem(
      name: json['name'] ?? '',
      quantity: json['quantity'] ?? 1,
      price: (json['price'] ?? 0).toDouble(),
      total: (json['total'] ?? json['price'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'quantity': quantity,
      'price': price,
      'total': total,
    };
  }
}
