import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/api_endpoints.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_exceptions.dart';
import '../models/credit_model.dart';

class CreditState {
  final CreditModel? credit;
  final bool isLoading;
  final String? error;

  const CreditState({
    this.credit,
    this.isLoading = false,
    this.error,
  });

  CreditState copyWith({
    CreditModel? credit,
    bool? isLoading,
    String? error,
  }) {
    return CreditState(
      credit: credit ?? this.credit,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class CreditNotifier extends StateNotifier<CreditState> {
  CreditNotifier() : super(const CreditState());

  Future<void> fetchCredit() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await ApiClient.instance.get(ApiEndpoints.customerCredit);

      if (response.statusCode == 200) {
        final credit = CreditModel.fromJson(response.data['data'] ?? response.data);
        state = state.copyWith(
          credit: credit,
          isLoading: false,
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          error: 'فشل في تحميل بيانات الائتمان',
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

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final creditProvider = StateNotifierProvider<CreditNotifier, CreditState>((ref) {
  return CreditNotifier();
});
