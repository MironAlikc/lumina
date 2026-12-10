import 'package:flutter/services.dart';

class MoneyLengthFormatter extends TextInputFormatter {
  const MoneyLengthFormatter({this.maxDigits = 12});

  final int maxDigits;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '').length;
    return digits > maxDigits ? oldValue : newValue;
  }
}
