class ApiEndpoints {
  ApiEndpoints._();

  static const String baseUrl = 'https://bariqalyuser.pythonanywhere.com/api/v1';

  // Auth
  static const String login = '/auth/customer/login';
  static const String me = '/auth/me';
  static const String refreshToken = '/auth/refresh';

  // Customer
  static const String customerMe = '/customers/me';
  static const String customerCredit = '/customers/me/credit';
  static const String customerCreditHealth = '/customers/me/credit/health';

  // Transactions
  static const String transactions = '/customers/me/transactions';
  static String transactionDetails(String id) => '/customers/me/transactions/$id';
  static String confirmTransaction(String id) => '/customers/me/transactions/$id/confirm';
  static String rejectTransaction(String id) => '/customers/me/transactions/$id/reject';

  // Payments
  static const String payments = '/customers/me/payments';
  static String paymentDetails(String id) => '/customers/me/payments/$id';

  // Notifications
  static const String notifications = '/customers/me/notifications';
  static String readNotification(String id) => '/customers/me/notifications/$id/read';
  static const String readAllNotifications = '/customers/me/notifications/read-all';

  // Merchants
  static const String merchants = '/merchants/public';

  // Devices (for push notifications)
  static const String devices = '/customers/me/devices';
  static String deleteDevice(String id) => '/customers/me/devices/$id';
}
