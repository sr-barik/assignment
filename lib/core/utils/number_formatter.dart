class NumberFormatter {
  NumberFormatter._();

  static String compact(int number) {
    if (number >= 1000000) {
      final value = number / 1000000;
      return '${_trim(value)}M';
    } else if (number >= 1000) {
      final value = number / 1000;
      return '${_trim(value)}K';
    }
    return number.toString();
  }

  static String _trim(double value) {
    final str = value.toStringAsFixed(1);
    return str.endsWith('.0') ? str.substring(0, str.length - 2) : str;
  }
}
