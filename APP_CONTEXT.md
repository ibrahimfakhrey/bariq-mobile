# Bariq Mobile App - Project Context

## Overview
**App Name:** Bariq (بريق)
**Type:** Buy Now, Pay Later (BNPL) Customer App
**Platform:** iOS & Android (Flutter)
**Language Support:** Arabic (RTL) & English

## Technical Stack
- **Framework:** Flutter 3.24.5
- **State Management:** Riverpod (flutter_riverpod)
- **Navigation:** GoRouter
- **Networking:** Dio with JWT interceptor
- **Storage:** flutter_secure_storage, shared_preferences
- **Biometrics:** local_auth

## iOS Configuration
- **Bundle Identifier:** `com.bariq.bariqMobile`
- **Development Team:** `52D8TDFTXN`
- **Minimum iOS Version:** 12.0

## API
- **Base URL:** `https://bariqalyuser.pythonanywhere.com/api/v1`
- **Authentication:** JWT Bearer tokens
- **Endpoints:**
  - POST `/auth/login/` - Login
  - POST `/auth/logout/` - Logout
  - GET `/auth/user/` - Current user
  - PUT `/auth/user/update/` - Update profile
  - GET `/credit/info/` - Credit info
  - GET `/transactions/` - List transactions
  - GET `/transactions/{id}/` - Transaction details
  - POST `/transactions/{id}/confirm/` - Confirm transaction
  - POST `/transactions/{id}/reject/` - Reject transaction
  - GET `/payments/history/` - Payment history
  - POST `/payments/pay/` - Make payment
  - GET `/notifications/` - List notifications
  - POST `/notifications/{id}/read/` - Mark as read
  - GET `/merchants/` - List merchants

## Theme Colors
```dart
Primary: #0D9488 (Teal)
Primary Dark: #0F766E
Primary Light: #5EEAD4
Secondary: #F59E0B (Amber)
Background: #F8FAFC
Surface: #FFFFFF
Text Primary: #1E293B
Text Secondary: #64748B
Success: #10B981
Warning: #F59E0B
Error: #EF4444
```

## Project Structure
```
lib/
├── main.dart                 # Entry point
├── app.dart                  # App widget with MaterialApp
├── core/
│   ├── constants/
│   │   ├── app_colors.dart
│   │   ├── app_text_styles.dart
│   │   └── api_endpoints.dart
│   ├── theme/
│   │   └── app_theme.dart
│   ├── network/
│   │   ├── api_client.dart
│   │   └── api_interceptor.dart
│   ├── storage/
│   │   ├── secure_storage_service.dart
│   │   └── preferences_service.dart
│   └── router/
│       └── app_router.dart
├── features/
│   ├── auth/
│   │   ├── screens/
│   │   │   ├── splash_screen.dart
│   │   │   └── login_screen.dart
│   │   └── widgets/
│   ├── home/
│   │   ├── screens/
│   │   │   └── home_screen.dart
│   │   └── widgets/
│   │       ├── credit_card_widget.dart
│   │       ├── quick_stats_widget.dart
│   │       └── recent_transactions_widget.dart
│   ├── transactions/
│   │   ├── screens/
│   │   │   ├── transactions_screen.dart
│   │   │   └── transaction_details_screen.dart
│   │   └── widgets/
│   │       └── transaction_card.dart
│   ├── payments/
│   │   ├── screens/
│   │   │   ├── pay_screen.dart
│   │   │   ├── qr_code_screen.dart
│   │   │   ├── pay_dues_screen.dart
│   │   │   ├── payment_confirmation_screen.dart
│   │   │   └── payment_success_screen.dart
│   │   └── widgets/
│   ├── profile/
│   │   ├── screens/
│   │   │   ├── profile_screen.dart
│   │   │   ├── edit_profile_screen.dart
│   │   │   ├── credit_info_screen.dart
│   │   │   ├── payment_history_screen.dart
│   │   │   └── security_settings_screen.dart
│   │   └── widgets/
│   ├── notifications/
│   │   ├── screens/
│   │   │   └── notifications_screen.dart
│   │   └── widgets/
│   │       └── notification_card.dart
│   └── merchants/
│       ├── screens/
│       │   └── merchants_screen.dart
│       └── widgets/
│           └── merchant_card.dart
├── shared/
│   ├── widgets/
│   │   ├── app_button.dart
│   │   ├── app_text_field.dart
│   │   ├── app_card.dart
│   │   ├── loading_overlay.dart
│   │   └── no_internet_widget.dart
│   ├── providers/
│   │   ├── auth_provider.dart
│   │   ├── user_provider.dart
│   │   ├── credit_provider.dart
│   │   ├── transactions_provider.dart
│   │   ├── notifications_provider.dart
│   │   └── connectivity_provider.dart
│   └── models/
│       ├── user_model.dart
│       ├── credit_model.dart
│       ├── transaction_model.dart
│       ├── notification_model.dart
│       └── merchant_model.dart
└── l10n/
    ├── app_ar.arb
    └── app_en.arb
```

## Screens (16 Total)
1. Splash Screen - Logo animation, token check
2. Login Screen - Username/password, biometric toggle
3. Home Dashboard - Credit card, stats, recent transactions
4. Transactions List - Filtered list with infinite scroll
5. Transaction Details - Full details, confirm/reject
6. Pay Screen - Payment options hub
7. QR Code Screen - Customer bariq ID as QR
8. Pay Dues Screen - Select transactions to pay
9. Payment Confirmation - Method selection, summary
10. Payment Success - Success animation
11. Profile Screen - Menu navigation
12. Edit Profile - Update user info form
13. Credit Info - Credit details, health score
14. Payment History - Past payments list
15. Security Settings - Biometric toggles, password
16. Notifications List - Grouped by date
17. Merchants List - Searchable with categories

## Dependencies (pubspec.yaml)
```yaml
dependencies:
  flutter_riverpod: ^2.4.9
  riverpod_annotation: ^2.3.3
  dio: ^5.4.0
  go_router: ^13.0.0
  flutter_secure_storage: ^9.0.0
  shared_preferences: ^2.2.2
  local_auth: ^2.1.8
  connectivity_plus: ^5.0.2
  qr_flutter: ^4.1.0
  lottie: ^2.7.0
  cached_network_image: ^3.3.0
  shimmer: ^3.0.0
  flutter_svg: ^2.0.9
  google_fonts: ^6.1.0
  intl: ^0.19.0
  easy_localization: ^3.0.3
  url_launcher: ^6.2.2
  package_info_plus: ^5.0.1
  screen_brightness: ^0.2.2+1
  cupertino_icons: ^1.0.8
```

## Navigation Structure
- Bottom Navigation (4 tabs):
  1. Home (`/`)
  2. Transactions (`/transactions`)
  3. Pay (`/pay`)
  4. Profile (`/profile`)

## Known Issues Fixed
1. **intl version conflict** - Updated to ^0.19.0
2. **connectivity_plus API** - Uses dynamic type handling for compatibility

## Build Commands
```bash
# iOS Archive (from Xcode for proper signing)
# Open Runner.xcworkspace → Product → Archive

# Android APK
flutter build apk --release

# Android App Bundle
flutter build appbundle --release
```

## Notes
- Firebase/FCM not implemented yet (skipped for initial build)
- App uses Google Fonts (Cairo) for Arabic support
- RTL layout automatically applied for Arabic locale
