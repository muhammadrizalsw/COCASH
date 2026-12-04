import 'package:intl/intl.dart';

class CurrencyFormat {
  static String toIdr(dynamic number) {
    final value = int.tryParse(number.toString()) ?? 0;
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(value);
  }
}