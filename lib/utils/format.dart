const List<String> _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

// 1000000 kobo becomes ₦10,000.00
String nairaFromKobo(int kobo) {
  final naira = kobo ~/ 100;
  final cents = (kobo % 100).toString().padLeft(2, '0');
  final whole = naira.toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (m) => ',',
      );
  return '₦$whole.$cents';
}

String clockTime(DateTime d) {
  final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final minute = d.minute.toString().padLeft(2, '0');
  final suffix = d.hour >= 12 ? 'PM' : 'AM';
  return '$hour:$minute $suffix';
}

String fullDate(DateTime? d) {
  if (d == null) return '--';
  return '${d.day} ${_months[d.month - 1]} ${d.year}';
}

// Today, Yesterday, or a date. Used for the group headings in History.
String dayLabel(DateTime? d) {
  if (d == null) return 'Just now';
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(d.year, d.month, d.day);
  final diff = today.difference(day).inDays;
  if (diff == 0) return 'Today';
  if (diff == 1) return 'Yesterday';
  return fullDate(d);
}

// Today, 9:15 AM / Yesterday, 7:30 PM / 24 Nov, 6:20 PM
String txnTime(DateTime? d) {
  if (d == null) return 'Just now';
  final label = dayLabel(d);
  if (label == 'Today' || label == 'Yesterday') {
    return '$label, ${clockTime(d)}';
  }
  return '${d.day} ${_months[d.month - 1]}, ${clockTime(d)}';
}