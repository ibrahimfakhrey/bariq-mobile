import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:screen_brightness/screen_brightness.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/models/credit_model.dart';
import '../../../../shared/providers/auth_provider.dart';
import '../../../../shared/providers/credit_provider.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';

class QrCodeTab extends ConsumerStatefulWidget {
  const QrCodeTab({super.key});

  @override
  ConsumerState<QrCodeTab> createState() => _QrCodeTabState();
}

class _QrCodeTabState extends ConsumerState<QrCodeTab> {
  double _originalBrightness = 0.5;
  bool _isBrightnessIncreased = false;

  @override
  void initState() {
    super.initState();
    _saveBrightness();
  }

  Future<void> _saveBrightness() async {
    try {
      _originalBrightness = await ScreenBrightness().current;
    } catch (e) {
      // Ignore brightness errors
    }
  }

  Future<void> _toggleBrightness() async {
    try {
      if (_isBrightnessIncreased) {
        await ScreenBrightness().setScreenBrightness(_originalBrightness);
      } else {
        await ScreenBrightness().setScreenBrightness(1.0);
      }
      setState(() {
        _isBrightnessIncreased = !_isBrightnessIncreased;
      });
    } catch (e) {
      // Ignore brightness errors
    }
  }

  @override
  void dispose() {
    // Restore original brightness
    if (_isBrightnessIncreased) {
      ScreenBrightness().setScreenBrightness(_originalBrightness);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final creditState = ref.watch(creditProvider);
    final user = authState.user;
    final bariqId = user?.bariqId ?? '123456';

    final credit = creditState.credit ??
        CreditModel(
          creditLimit: 4000,
          usedAmount: 1500,
          availableCredit: 2500,
          dueAmount: 800,
        );

    return SingleChildScrollView(
      padding: AppSpacing.paddingLg,
      child: Column(
        children: [
          const SizedBox(height: 16),
          // QR Code Card
          AppCard(
            padding: AppSpacing.paddingLg,
            child: Column(
              children: [
                // QR Code
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: AppSpacing.borderRadiusMd,
                    border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                  ),
                  child: QrImageView(
                    data: bariqId,
                    version: QrVersions.auto,
                    size: 200,
                    backgroundColor: Colors.white,
                    eyeStyle: const QrEyeStyle(
                      eyeShape: QrEyeShape.square,
                      color: AppColors.primary,
                    ),
                    dataModuleStyle: const QrDataModuleStyle(
                      dataModuleShape: QrDataModuleShape.square,
                      color: AppColors.secondary,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Bariq ID
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: AppSpacing.borderRadiusFull,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'رقم بريق: ',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        bariqId,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: AppColors.primary,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // Instructions
          Text(
            'أظهر هذا الرمز للكاشير\nعند الدفع في المتجر',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          // Brightness button
          AppButton(
            text: _isBrightnessIncreased ? 'تقليل السطوع' : 'زيادة السطوع',
            icon: _isBrightnessIncreased
                ? Icons.brightness_low
                : Icons.brightness_high,
            variant: AppButtonVariant.outline,
            onPressed: _toggleBrightness,
          ),
          const SizedBox(height: 32),
          // Available balance
          AppCard(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'الرصيد المتاح',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
                Text(
                  Formatters.formatCurrency(credit.availableCredit),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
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
}
