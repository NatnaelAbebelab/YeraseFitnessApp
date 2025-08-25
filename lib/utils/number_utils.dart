class NumberUtils {
  static String formatDouble(double? value, {int fractionDigits = 2, String defaultValue = 'N/A'}) {
    if (value == null) {
      return defaultValue;
    }
    return value.toStringAsFixed(fractionDigits);
  }
}