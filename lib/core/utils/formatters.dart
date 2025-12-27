import 'package:intl/intl.dart';

class Formatters {
  Formatters._();

  // Currency formatting
  static String formatCurrency(double amount, {bool showSymbol = true}) {
    final formatter = NumberFormat('#,##0.00', 'ar');
    final formatted = formatter.format(amount);
    return showSymbol ? '$formatted ريال' : formatted;
  }

  static String formatCurrencyCompact(double amount) {
    if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)} مليون';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)} ألف';
    }
    return formatCurrency(amount);
  }

  // Date formatting
  static String formatDate(DateTime date) {
    final formatter = DateFormat('d MMMM yyyy', 'ar');
    return formatter.format(date);
  }

  static String formatDateShort(DateTime date) {
    final formatter = DateFormat('d MMM', 'ar');
    return formatter.format(date);
  }

  static String formatDateTime(DateTime date) {
    final formatter = DateFormat('d MMMM yyyy، h:mm a', 'ar');
    return formatter.format(date);
  }

  static String formatTime(DateTime date) {
    final formatter = DateFormat('h:mm a', 'ar');
    return formatter.format(date);
  }

  static String formatRelativeDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 1) {
      return 'الآن';
    } else if (difference.inMinutes < 60) {
      return 'منذ ${difference.inMinutes} دقيقة';
    } else if (difference.inHours < 24) {
      return 'منذ ${difference.inHours} ساعة';
    } else if (difference.inDays == 1) {
      return 'أمس';
    } else if (difference.inDays < 7) {
      return 'منذ ${difference.inDays} أيام';
    } else {
      return formatDateShort(date);
    }
  }

  static String formatDueDate(DateTime dueDate) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(dueDate.year, dueDate.month, dueDate.day);
    final difference = due.difference(today).inDays;

    if (difference < 0) {
      return 'متأخر بـ ${-difference} يوم';
    } else if (difference == 0) {
      return 'مستحق اليوم';
    } else if (difference == 1) {
      return 'مستحق غداً';
    } else {
      return 'بعد $difference يوم';
    }
  }

  // Phone formatting
  static String formatPhone(String phone) {
    if (phone.length == 10) {
      return '${phone.substring(0, 3)} ${phone.substring(3, 6)} ${phone.substring(6)}';
    } else if (phone.length == 9) {
      return '0${phone.substring(0, 2)} ${phone.substring(2, 5)} ${phone.substring(5)}';
    }
    return phone;
  }

  // Transaction reference
  static String formatTransactionRef(String ref) {
    return ref.toUpperCase();
  }

  // Percentage
  static String formatPercentage(double value) {
    return '${value.toStringAsFixed(0)}%';
  }
}
