class AppDateUtils {
  /// Format yyyy-MM-dd → dd/MM/yyyy
  static String formatDate(String rawDate) {
    if (rawDate.isEmpty || rawDate == '0000-00-00') return '-';
    try {
      final parts = rawDate.split('-');
      if (parts.length != 3) return rawDate;
      return '${parts[2]}/${parts[1]}/${parts[0]}';
    } catch (_) {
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
