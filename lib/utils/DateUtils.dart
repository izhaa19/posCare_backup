class AppDateUtils {
  /// Format yyyy-MM-dd atau ISO 8601 → dd/MM/yyyy
  static String formatDate(String rawDate) {
    if (rawDate.isEmpty || rawDate == '0000-00-00') return '-';
    try {
      // Parse ISO 8601 (2022-02-22T00:00:00.000000Z) atau yyyy-MM-dd
      final dt = DateTime.parse(rawDate);
      final dd = dt.day.toString().padLeft(2, '0');
      final mm = dt.month.toString().padLeft(2, '0');
      final yyyy = dt.year.toString();
      return '$dd/$mm/$yyyy';
    } catch (_) {
      // Fallback: split manual untuk format yyyy-MM-dd
      try {
        final parts = rawDate.split('-');
        if (parts.length >= 3) {
          final day = parts[2].split('T')[0]; // ambil sebelum 'T' jika ada
          return '$day/${parts[1]}/${parts[0]}';
        }
      } catch (_) {}
      return rawDate;
    }
  }

  /// Calculate age in months between two yyyy-MM-dd strings
  static double calculateAgeInMonths(String dobString, String measureDateString) {
    try {
      final dob = DateTime.parse(dobString);
      final measure = DateTime.parse(measureDateString);
      if (measure.isBefore(dob)) return 0;

      int years = measure.year - dob.year;
      int months = measure.month - dob.month;
      int days = measure.day - dob.day;

      double totalMonths = (years * 12 + months).toDouble();
      if (days < 0) totalMonths--;
      return totalMonths < 0 ? 0 : totalMonths;
    } catch (_) {
      return 0;
    }
  }
}
