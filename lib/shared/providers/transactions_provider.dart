import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/api_endpoints.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_exceptions.dart';
import '../models/transaction_model.dart';

class TransactionsState {
  final List<TransactionModel> transactions;
  final bool isLoading;
  final bool isLoadingMore;
  final String? error;
  final int currentPage;
  final bool hasMore;
  final String? currentFilter;

  const TransactionsState({
    this.transactions = const [],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
    this.currentPage = 1,
    this.hasMore = true,
    this.currentFilter,
  });

  TransactionsState copyWith({
    List<TransactionModel>? transactions,
    bool? isLoading,
    bool? isLoadingMore,
    String? error,
    int? currentPage,
    bool? hasMore,
    String? currentFilter,
  }) {
    return TransactionsState(
      transactions: transactions ?? this.transactions,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: error,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      currentFilter: currentFilter ?? this.currentFilter,
    );
  }
}

class TransactionsNotifier extends StateNotifier<TransactionsState> {
  TransactionsNotifier() : super(const TransactionsState());

  Future<void> fetchTransactions({String? status, bool refresh = false}) async {
    if (refresh) {
      state = state.copyWith(
        isLoading: true,
        error: null,
        currentPage: 1,
        hasMore: true,
        currentFilter: status,
      );
    } else {
      state = state.copyWith(isLoading: true, error: null, currentFilter: status);
    }

    try {
      final queryParams = <String, dynamic>{
        'page': 1,
        'per_page': 20,
      };
      if (status != null && status.isNotEmpty) {
        queryParams['status'] = status;
      }

      print('Fetching transactions...');
      final response = await ApiClient.instance.get(
        ApiEndpoints.transactions,
        queryParameters: queryParams,
      );
      print('Transactions response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final responseData = response.data;
        // Handle nested data structure
        final data = responseData['data'] ?? responseData;
        List<dynamic> items = [];

        if (data is Map) {
          items = data['transactions'] ?? data['items'] ?? [];
        } else if (data is List) {
          items = data;
        }

        final transactions = items.map((e) => TransactionModel.fromJson(e)).toList();

        state = state.copyWith(
          transactions: transactions,
          isLoading: false,
          currentPage: 1,
          hasMore: transactions.length >= 20,
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          transactions: [],
          error: 'فشل في تحميل المعاملات',
        );
      }
    } on DioException catch (e) {
      String errorMessage;
      if (e.response?.data != null && e.response!.data is Map) {
        errorMessage = e.response!.data['message'] ?? 'فشل في تحميل المعاملات';
      } else {
        final error = ApiException.fromDioException(e);
        errorMessage = error.message;
      }
      state = state.copyWith(
        isLoading: false,
        transactions: [],
        error: errorMessage,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        transactions: [],
        error: 'حدث خطأ: ${e.toString()}',
      );
    }
  }

  Future<void> loadMore() async {
    if (state.isLoadingMore || !state.hasMore) return;

    state = state.copyWith(isLoadingMore: true);

    try {
      final nextPage = state.currentPage + 1;
      final queryParams = <String, dynamic>{
        'page': nextPage,
        'per_page': 20,
      };
      if (state.currentFilter != null && state.currentFilter!.isNotEmpty) {
        queryParams['status'] = state.currentFilter;
      }

      final response = await ApiClient.instance.get(
        ApiEndpoints.transactions,
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final data = response.data['data'] ?? response.data;
        final List<dynamic> items = data['transactions'] ?? data['items'] ?? data;
        final newTransactions = items.map((e) => TransactionModel.fromJson(e)).toList();

        state = state.copyWith(
          transactions: [...state.transactions, ...newTransactions],
          isLoadingMore: false,
          currentPage: nextPage,
          hasMore: newTransactions.length >= 20,
        );
      } else {
        state = state.copyWith(isLoadingMore: false);
      }
    } catch (e) {
      state = state.copyWith(isLoadingMore: false);
    }
  }

  Future<TransactionModel?> fetchTransactionDetails(String id) async {
    try {
      final response = await ApiClient.instance.get(
        ApiEndpoints.transactionDetails(id),
      );

      if (response.statusCode == 200) {
        return TransactionModel.fromJson(response.data['data'] ?? response.data);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<bool> confirmTransaction(String id) async {
    try {
      final response = await ApiClient.instance.post(
        ApiEndpoints.confirmTransaction(id),
      );

      if (response.statusCode == 200) {
        // Update local state
        final index = state.transactions.indexWhere((t) => t.id == id);
        if (index != -1) {
          final updated = state.transactions.toList();
          updated[index] = TransactionModel.fromJson({
            ...updated[index].toJson(),
            'status': 'confirmed',
          });
          state = state.copyWith(transactions: updated);
        }
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> rejectTransaction(String id, {String? reason}) async {
    try {
      final response = await ApiClient.instance.post(
        ApiEndpoints.rejectTransaction(id),
        data: reason != null ? {'reason': reason} : null,
      );

      if (response.statusCode == 200) {
        // Update local state
        final index = state.transactions.indexWhere((t) => t.id == id);
        if (index != -1) {
          final updated = state.transactions.toList();
          updated[index] = TransactionModel.fromJson({
            ...updated[index].toJson(),
            'status': 'cancelled',
          });
          state = state.copyWith(transactions: updated);
        }
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final transactionsProvider =
    StateNotifierProvider<TransactionsNotifier, TransactionsState>((ref) {
  return TransactionsNotifier();
});
