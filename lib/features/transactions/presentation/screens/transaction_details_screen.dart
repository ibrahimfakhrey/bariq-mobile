import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/models/transaction_model.dart';
import '../../../../shared/providers/transactions_provider.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/loading_overlay.dart';
import '../../../../shared/widgets/status_badge.dart';

class TransactionDetailsScreen extends ConsumerStatefulWidget {
  final String transactionId;

  const TransactionDetailsScreen({
    super.key,
    required this.transactionId,
  });

  @override
  ConsumerState<TransactionDetailsScreen> createState() =>
      _TransactionDetailsScreenState();
}

class _TransactionDetailsScreenState
    extends ConsumerState<TransactionDetailsScreen> {
  TransactionModel? _transaction;
  bool _isLoading = true;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _loadTransaction();
  }

  Future<void> _loadTransaction() async {
    setState(() => _isLoading = true);

    final transaction = await ref
        .read(transactionsProvider.notifier)
        .fetchTransactionDetails(widget.transactionId);

    if (mounted) {
      setState(() {
        _transaction = transaction;
        _isLoading = false;
      });
    }
  }

  Future<void> _confirmTransaction() async {
    final confirmed = await _showConfirmDialog();
    if (!confirmed) return;

    setState(() => _isProcessing = true);

    final success = await ref
        .read(transactionsProvider.notifier)
        .confirmTransaction(widget.transactionId);

    if (mounted) {
      setState(() => _isProcessing = false);

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم تأكيد المعاملة بنجاح'),
            backgroundColor: AppColors.success,
          ),
        );
        _loadTransaction();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('فشل تأكيد المعاملة'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _rejectTransaction() async {
    final confirmed = await _showRejectDialog();
    if (!confirmed) return;

    setState(() => _isProcessing = true);

    final success = await ref
        .read(transactionsProvider.notifier)
        .rejectTransaction(widget.transactionId);

    if (mounted) {
      setState(() => _isProcessing = false);

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم رفض المعاملة'),
            backgroundColor: AppColors.warning,
          ),
        );
        context.pop();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('فشل رفض المعاملة'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<bool> _showConfirmDialog() async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('تأكيد المعاملة؟'),
            content: Text(
              'سيتم خصم ${Formatters.formatCurrency(_transaction?.totalAmount ?? 0)} من رصيدك المتاح وإضافتها للمبلغ المستحق',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('إلغاء'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('تأكيد'),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<bool> _showRejectDialog() async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('رفض المعاملة؟'),
            content: const Text(
              'هل أنت متأكد من رفض هذه المعاملة؟',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('إلغاء'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                ),
                onPressed: () => Navigator.pop(context, true),
                child: const Text('رفض'),
              ),
            ],
          ),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('تفاصيل المعاملة'),
      ),
      body: _isLoading
          ? const Center(child: LoadingIndicator())
          : _transaction == null
              ? _buildErrorState()
              : LoadingOverlay(
                  isLoading: _isProcessing,
                  child: _buildContent(),
                ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            size: 64,
            color: AppColors.textLight,
          ),
          const SizedBox(height: 16),
          const Text('لم يتم العثور على المعاملة'),
          const SizedBox(height: 16),
          AppButton(
            text: 'إعادة المحاولة',
            onPressed: _loadTransaction,
            isFullWidth: false,
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    final transaction = _transaction!;

    return SingleChildScrollView(
      padding: AppSpacing.paddingMd,
      child: Column(
        children: [
          // Merchant header
          _buildMerchantHeader(transaction),
          const SizedBox(height: 24),
          // Amount card
          _buildAmountCard(transaction),
          const SizedBox(height: 24),
          // Details card
          _buildDetailsCard(transaction),
          // Items card
          if (transaction.items != null && transaction.items!.isNotEmpty) ...[
            const SizedBox(height: 24),
            _buildItemsCard(transaction),
          ],
          const SizedBox(height: 24),
          // Amount breakdown
          _buildBreakdownCard(transaction),
          // Action buttons
          if (transaction.canConfirm) ...[
            const SizedBox(height: 32),
            AppButton(
              text: 'تأكيد',
              icon: Icons.check_circle_outline,
              onPressed: _confirmTransaction,
            ),
            const SizedBox(height: 12),
            AppButton(
              text: 'رفض',
              icon: Icons.cancel_outlined,
              variant: AppButtonVariant.outline,
              onPressed: _rejectTransaction,
            ),
          ],
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildMerchantHeader(TransactionModel transaction) {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Center(
            child: Icon(
              Icons.store_rounded,
              color: AppColors.primary,
              size: 40,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          transaction.merchantName,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
          textAlign: TextAlign.center,
        ),
        if (transaction.branchName != null) ...[
          const SizedBox(height: 4),
          Text(
            transaction.branchName!,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
        ],
      ],
    );
  }

  Widget _buildAmountCard(TransactionModel transaction) {
    return AppCard(
      backgroundColor: _getStatusBackgroundColor(transaction.status),
      child: Column(
        children: [
          Text(
            Formatters.formatCurrency(transaction.totalAmount),
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 12),
          StatusBadge(status: transaction.transactionStatus),
        ],
      ),
    );
  }

  Widget _buildDetailsCard(TransactionModel transaction) {
    return AppCard(
      child: Column(
        children: [
          _buildDetailRow('رقم المعاملة', transaction.referenceNumber),
          const Divider(),
          _buildDetailRow(
            'التاريخ',
            Formatters.formatDateTime(transaction.createdAt),
          ),
          if (transaction.dueDate != null) ...[
            const Divider(),
            _buildDetailRow(
              'تاريخ الاستحقاق',
              Formatters.formatDate(transaction.dueDate!),
            ),
          ],
          if (transaction.branchName != null) ...[
            const Divider(),
            _buildDetailRow('الفرع', transaction.branchName!),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemsCard(TransactionModel transaction) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'المنتجات',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 12),
          ...transaction.items!.map((item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                    Text(
                      Formatters.formatCurrency(item.total),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildBreakdownCard(TransactionModel transaction) {
    return AppCard(
      child: Column(
        children: [
          _buildDetailRow(
            'المجموع الفرعي',
            Formatters.formatCurrency(transaction.amount),
          ),
          if (transaction.discount != null && transaction.discount! > 0) ...[
            const Divider(),
            _buildDetailRow(
              'الخصم',
              '-${Formatters.formatCurrency(transaction.discount!)}',
            ),
          ],
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'الإجمالي',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Text(
                  Formatters.formatCurrency(transaction.totalAmount),
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusBackgroundColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return AppColors.statusPending.withOpacity(0.05);
      case 'confirmed':
        return AppColors.statusConfirmed.withOpacity(0.05);
      case 'completed':
        return AppColors.statusCompleted.withOpacity(0.05);
      case 'cancelled':
        return AppColors.statusCancelled.withOpacity(0.05);
      default:
        return AppColors.surface;
    }
  }
}
