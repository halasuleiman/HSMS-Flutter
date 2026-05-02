import 'package:intl/intl.dart';

class DateHelper {
  static String formatDate(DateTime date, {String pattern = 'EEEE, MMMM d, yyyy'}) {
    return DateFormat(pattern).format(date);
  }

  static String getCurrentFormattedDate() {
    return formatDate(DateTime.now());
  }

  static String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  static String getRelativeTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inMinutes < 60) return '${difference.inMinutes} minutes ago';
    if (difference.inHours < 24) return '${difference.inHours} hours ago';
    if (difference.inDays < 7) return '${difference.inDays} days ago';
    return DateFormat('MMM d, yyyy').format(dateTime);
  }
}