const _months = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

/// Formats an ISO date string ('yyyy-MM-dd') as e.g. 'January 15, 1990'.
/// Returns the raw string unchanged if it can't be parsed.
String formatDob(String isoDate) {
  final date = DateTime.tryParse(isoDate);
  if (date == null) return isoDate;
  return '${_months[date.month - 1]} ${date.day}, ${date.year}';
}

/// Formats a [DateTime] as an ISO date string ('yyyy-MM-dd') for storage.
String dobToIso(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}
