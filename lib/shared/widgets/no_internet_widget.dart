import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import 'app_button.dart';

class NoInternetWidget extends StatelessWidget {
  final VoidCallback? onRetry;

  const NoInternetWidget({
    super.key,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: AppSpacing.paddingLg,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.background,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.signal_wifi_off_rounded,
                size: 60,
                color: AppColors.textLight,
              ),
            ),
            AppSpacing.verticalGapLg,
            Text(
              'لا يوجد اتصال بالإنترنت',
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            AppSpacing.verticalGapSm,
            Text(
              'يرجى التحقق من اتصالك بالإنترنت\nوالمحاولة مرة أخرى',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
              textAlign: TextAlign.center,
            ),
            AppSpacing.verticalGapXl,
            if (onRetry != null)
              AppButton(
                text: 'إعادة المحاولة',
                icon: Icons.refresh,
                onPressed: onRetry,
                isFullWidth: false,
              ),
          ],
        ),
      ),
    );
  }
}

class NoInternetOverlay extends StatelessWidget {
  final VoidCallback? onRetry;

  const NoInternetOverlay({
    super.key,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      child: SafeArea(
        child: NoInternetWidget(onRetry: onRetry),
      ),
    );
  }
}
