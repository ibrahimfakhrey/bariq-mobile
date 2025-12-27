import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/models/transaction_model.dart';
import '../../../../shared/providers/credit_provider.dart';
import '../../../../shared/providers/transactions_provider.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/loading_overlay.dart';

class PayDuesTab extends ConsumerStatefulWidget {
  const PayDuesTab({super.key});

  @override
  ConsumerState<PayDuesTab> createState() => _PayDuesTabState();
}

class _PayDuesTabState extends ConsumerState<PayDuesTab> {
  final Set<String> _selectedTransactions = {};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await ref
        .read(transactionsProvider.notifier)
        .fetchTransactions(status: 'confirmed', refresh: true);
  }

  double get _totalSelected {
    final transactions = ref.read(transactionsProvider).transactions;
    return transactions
        .where((t) => _selectedTransactions.contains(t.id))
        .fold(0.0, (sum, t) => sum + t.totalAmount);
  }

  void _toggleTransaction(String id) {
    setState(() {
      if (_selectedTransactions.contains(id)) {
        _selectedTransactions.remove(id);
      } else {
        _selectedTransactions.add(id);
      }
    });
  }

  void _selectAll() {
    final transactions = ref.read(transactionsProvider).transactions;
    setState(() {
      if (_selectedTransactions.length == transactions.length) {
        _selectedTransactions.clear();
      } else {
        _selectedTransactions.addAll(transactions.map((t) => t.id));
      }
    });
  }

  void _proceedToPayment() {
    if (_selectedTransactions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يرجى اختيار معاملة واحدة على الأقل'),
        ),
      );
      return;
    }

    context.push('/pay/confirm', extra: {
      'transactionIds': _selectedTransactions.toList(),
      'totalAmount': _totalSelected,
    });
  }

  @override
  Widget build(BuildContext context) {
    final creditState = ref.watch(creditProvider);
    final transactionsState = ref.watch(transactionsProvider);

    final dueAmount = creditState.credit?.dueAmount ?? 0;
    final confirmedTransactions = transactionsState.transactions
        .where((t) => t.status.toLowerCase() == 'confirmed')
        .toList();

    return transactionsState.isLoading
        ? const Center(child: LoadingIndicator())
        : Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: AppSpacing.paddingMd,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Total due card
                      AppCard(
                        backgroundColor: AppColors.primary.withOpacity(0.05),
                        child: Column(
                          children: [
                            Text(
                              'المبلغ المستحق',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              Formatters.formatCurrency(dueAmount),
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Transactions header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'المعاملات المستحقة',
                            style:
                                Theme.of(context).textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                          ),
                          if (confirmedTransactions.isNotEmpty)
                            TextButton(
                              onPressed: _selectAll,
                              child: Text(
                                _selectedTransactions.length ==
                                        confirmedTransactions.length
                                    ? 'إلغاء الكل'
                                    : 'تحديد الكل',
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Transactions list
                      if (confirmedTransactions.isEmpty)
                        AppCard(
                          child: Center(
                            child: Padding(
                              padding: AppSpacing.paddingLg,
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.check_circle_outline,
                                    size: 48,
                                    color: AppColors.success,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'لا توجد مستحقات حالياً',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: AppColors.textSecondary,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      else
                        ...confirmedTransactions.map((transaction) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _TransactionSelectCard(
                                transaction: transaction,
                                isSelected:
                                    _selectedTransactions.contains(transaction.id),
                                onTap: () => _toggleTransaction(transaction.id),
                              ),
                            )),
                    ],
                  ),
                ),
              ),
              // Bottom bar
              if (confirmedTransactions.isNotEmpty)
                Container(
                  padding: AppSpacing.paddingMd,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, -5),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'المبلغ المحدد:',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            Text(
                              Formatters.formatCurrency(_totalSelected),
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        AppButton(
                          text: 'ادفع الآن',
                          icon: Icons.payment,
                          onPressed: _selectedTransactions.isNotEmpty
                              ? _proceedToPayment
                              : null,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
  }
}

class _TransactionSelectCard extends StatelessWidget {
  final TransactionModel transaction;
  final bool isSelected;
  final VoidCallback onTap;

  const _TransactionSelectCard({
    required this.transaction,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      backgroundColor: isSelected
          ? AppColors.primary.withOpacity(0.05)
          : AppColors.surface,
      child: Row(
        children: [
          // Checkbox
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: isSelected ? AppColors.primary : AppColors.textLight,
                width: 2,
              ),
            ),
            child: isSelected
                ? const Icon(
                    Icons.check,
                    size: 16,
                    color: Colors.white,
                  )
                : null,
          ),
          const SizedBox(width: 12),
          // Merchant icon
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Center(
              child: Icon(
                Icons.store_rounded,
                color: AppColors.primary,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.merchantName,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  transaction.dueDate != null
                      ? Formatters.formatDueDate(transaction.dueDate!)
                      : Formatters.formatDateShort(transaction.createdAt),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: _getDueDateColor(transaction.dueDate),
                      ),
                ),
              ],
            ),
          ),
          // Amount
          Text(
            Formatters.formatCurrency(transaction.totalAmount),
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }

  Color _getDueDateColor(DateTime? dueDate) {
    if (dueDate == null) return AppColors.textSecondary;

    final now = DateTime.now();
    final difference = dueDate.difference(now).inDays;

    if (difference < 0) return AppColors.error;
    if (difference <= 3) return AppColors.warning;
    return AppColors.textSecondary;
  }
}
