/// Presentation helpers for catalogue values.
///
/// The backend stores stable machine identifiers (`senior_secondary`,
/// `previous_year_papers`). These helpers turn them into readable labels
/// without changing the identifiers sent back to the server.
abstract final class CatalogueLabels {
  static const _currencySymbols = <String, String>{'INR': '₹'};

  /// Formats an integer paise amount. Zero is shown as `Free`.
  static String price(int paise, String currency) {
    if (paise <= 0) return 'Free';
    final symbol = _currencySymbols[currency] ?? '$currency ';
    final major = paise ~/ 100;
    final minor = paise % 100;
    final grouped = _groupThousands(major);
    return minor == 0
        ? '$symbol$grouped'
        : '$symbol$grouped.${minor.toString().padLeft(2, '0')}';
  }

  static String classLevel(int level) => 'Class $level';

  static String humanize(String value) {
    if (value.isEmpty) return value;
    final words = value.replaceAll('_', ' ').trim();
    final first = words[0].toUpperCase();
    return '$first${words.substring(1)}';
  }

  static String qualification(String value) {
    return switch (value) {
      'primary' => 'Primary (1–5)',
      'middle' => 'Middle (6–8)',
      'secondary' => 'Secondary (9–10)',
      'senior_secondary' => 'Senior secondary (11–12)',
      _ => humanize(value),
    };
  }

  static String _groupThousands(int value) {
    final digits = value.toString();
    if (digits.length <= 3) return digits;
    final lastThree = digits.substring(digits.length - 3);
    final rest = digits.substring(0, digits.length - 3);
    final buffer = StringBuffer();
    for (var i = 0; i < rest.length; i++) {
      final remaining = rest.length - i;
      buffer.write(rest[i]);
      if (remaining > 1 && remaining % 2 == 1) buffer.write(',');
    }
    return '$buffer,$lastThree';
  }

  const CatalogueLabels._();
}
