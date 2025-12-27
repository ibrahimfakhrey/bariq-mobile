import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../shared/models/credit_model.dart';
import '../../../../shared/models/transaction_model.dart';
import '../../../../shared/providers/auth_provider.dart';
import '../../../../shared/providers/credit_provider.dart';
import '../../../../shared/providers/transactions_provider.dart';
import '../../../../shared/providers/notifications_provider.dart';
import '../../../../shared/widgets/loading_overlay.dart';
import '../widgets/credit_card_widget.dart';
import '../widgets/quick_stats_widget.dart';
import '../widgets/recent_transactions_widget.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await Future.wait([
      ref.read(creditProvider.notifier).fetchCredit(),
      ref.read(transactionsProvider.notifier).fetchTransactions(refresh: true),
      ref.read(notificationsProvider.notifier).fetchNotifications(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final creditState = ref.watch(creditProvider);
    final transactionsState = ref.watch(transactionsProvider);
    final notificationsState = ref.watch(notificationsProvider);

    final isLoading = creditState.isLoading || transactionsState.isLoading;
    final user = authState.user;
    final unreadCount = notificationsState.unreadCount;

    // Use actual credit data or mock data for UI
    final credit = creditState.credit ??
        CreditModel(
          creditLimit: 4000,
          usedAmount: 1500,
          availableCredit: 2500,
          dueAmount: 800,
          healthStatus: 'excellent',
          healthScore: 95,
          nextPaymentDate: DateTime.now().add(const Duration(days: 3)),
          nextPaymentAmount: 500,
        );

    final transactions = transactionsState.transactions.take(3).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: _loadData,
        color: AppColors.primary,
        child: CustomScrollView(
          slivers: [
            // App Bar
            SliverAppBar(
              floating: true,
              backgroundColor: AppColors.background,
              elevation: 0,
              title: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'مرحباً، ${user?.firstName ?? 'مستخدم'} 👋',
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              actions: [
                Stack(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.notifications_outlined),
                      onPressed: () {
                        context.push('/notifications');
                      },
                    ),
                    // Notification badge
                    if (unreadCount > 0)
                      Positioned(
                        right: 8,
                        top: 8,
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: const BoxDecoration(
                            color: AppColors.error,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              unreadCount > 9 ? '9+' : '$unreadCount',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
            // Content
            SliverPadding(
              padding: AppSpacing.paddingMd,
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Credit Card
                  CreditCardWidget(credit: credit),
                  const SizedBox(height: 24),
                  // Quick Stats
                  QuickStatsWidget(credit: credit),
                  const SizedBox(height: 24),
                  // Recent Transactions
                  RecentTransactionsWidget(
                    transactions: transactions,
                    onViewAll: () {
                      // Navigate to transactions tab
                      // This will be handled by the shell navigator
                    },
                    onTransactionTap: (transaction) {
                      context.push('/transactions/${transaction.id}');
                    },
                  ),
                  const SizedBox(height: 100), // Space for bottom nav
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
