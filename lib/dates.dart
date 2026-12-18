/// Date helpers. The server stores kickoff as "YYYY-MM-DD HH:MM:SS".

String isoDay(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

DateTime today() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

class DayOption {
  final String title;
  final DateTime date;
  DayOption(this.title, this.date);
  String get iso => isoDay(date);
}

/// Yesterday, Today, Tomorrow — the same three the website shows.
List<DayOption> threeDays() {
  final base = today();
  return [
    DayOption('Yesterday', base.subtract(const Duration(days: 1))),
    DayOption('Today', base),
    DayOption('Tomorrow', base.add(const Duration(days: 1))),
  ];
}

String dayTitle(DateTime date) {
  final base = today();
  final difference = date.difference(base).inDays;
  if (difference == -1) return 'Yesterday';
  if (difference == 0) return 'Today';
  if (difference == 1) return 'Tomorrow';
  return isoDay(date);
}

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// "2026-12-02" -> "Wed, Dec 2"
String prettyDay(DateTime date) {
  const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  return '${weekdays[date.weekday - 1]}, ${_months[date.month - 1]} ${date.day}';
}
