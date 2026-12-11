import 'package:intl/intl.dart';

extension DocuScanDate on DateTime {
  String get calendarLabel {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final date = DateTime(year, month, day);
    if (date == today) return 'Today';
    if (date == today.subtract(const Duration(days: 1))) return 'Yesterday';
    if (now.year == year) return DateFormat('MMM d').format(this);
    return DateFormat('MMM d, y').format(this);
  }

  String get relativeLabel {
    final diff = DateTime.now().difference(this);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return calendarLabel;
  }
}
