class CurrencyFormatter {
  const CurrencyFormatter._();

  static String format(
    num amount, {
    bool showSign = false,
    String suffix = ' บาท',
  }) {
    final value = amount.toDouble();
    final sign = showSign && value < 0 ? '-' : '';
    final absolute = value.abs();
    final text = absolute % 1 == 0
        ? absolute.toStringAsFixed(0)
        : absolute.toStringAsFixed(2);
    final parts = text.split('.');
    final digits = parts.first;
    final buffer = StringBuffer();

    for (var i = 0; i < digits.length; i++) {
      final positionFromEnd = digits.length - i;
      buffer.write(digits[i]);
      if (positionFromEnd > 1 && positionFromEnd % 3 == 1) {
        buffer.write(',');
      }
    }

    final decimal = parts.length > 1 ? '.${parts.last}' : '';
    return '$sign${buffer.toString()}$decimal$suffix';
  }
}
