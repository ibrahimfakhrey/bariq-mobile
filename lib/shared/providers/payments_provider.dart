import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/api_endpoints.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_exceptions.dart';
import '../models/payment_model.dart';

class PaymentsState {
  final List<PaymentModel> payments;
  final bool isLoading;
  final String? error;

  const PaymentsState({
    this.payments = const [],
    this.isLoading = false,
    this.error,
  });

  PaymentsState copyWith({
    List<PaymentModel>? payments,
    bool? isLoading,
    String? error,
  }) {
    return PaymentsState(
      payments: payments ?? this.payments,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class PaymentsNotifier extends StateNotifier<PaymentsState> {
  PaymentsNotifier() : super(const PaymentsState());

  Future<void> fetchPayments() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await ApiClient.instance.get(ApiEndpoints.payments);

      if (response.statusCode == 200) {
        final data = response.data['data'] ?? response.data;
        List<dynamic> items = [];

        if (data is Map) {
          items = data['payments'] ?? data['items'] ?? [];
        } else if (data is List) {
          items = data;
        }

        final payments = items.map((e) => PaymentModel.fromJson(e)).toList();
        state = state.copyWith(
          payments: payments,
          isLoading: false,
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          error: 'فشل في تحميل سجل المدفوعات',
        );
      }
    } on DioException catch (e) {
      final error = ApiException.fromDioException(e);
      state = state.copyWith(
        isLoading: false,
        error: error.message,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'حدث خطأ غير متوقع',
      );
    }
  }

  Future<PaymentModel?> makePayment({
    required List<String> transactionIds,
    required double amount,
    String paymentMethod = 'card',
  }) async {
    try {
      final response = await ApiClient.instance.post(
        ApiEndpoints.payments,
        data: {
          'transaction_ids': transactionIds,
          'amount': amount,
          'payment_method': paymentMethod,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data['data'] ?? response.data;
        final payment = PaymentModel.fromJson(data);

        // Add to local list
        state = state.copyWith(
          payments: [payment, ...state.payments],
        );

        return payment;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final paymentsProvider = StateNotifierProvider<PaymentsNotifier, PaymentsState>((ref) {
  return PaymentsNotifier();
});
