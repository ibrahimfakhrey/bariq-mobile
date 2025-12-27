import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'shared/providers/connectivity_provider.dart';
import 'shared/widgets/no_internet_widget.dart';

class BariqApp extends ConsumerWidget {
  const BariqApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isConnected = ref.watch(connectivityProvider);

    return MaterialApp.router(
      title: 'بريق',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: AppRouter.router,
      locale: const Locale('ar'),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Stack(
            children: [
              child ?? const SizedBox(),
              if (!isConnected)
                const NoInternetOverlay(),
            ],
          ),
        );
      },
    );
  }
}
