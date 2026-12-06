// توابع قالب‌بندی اعداد فارسی
import 'package:flutter/services.dart';

const List<String> _faDigits = <String>['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];

/// تبدیل ارقام لاتین به فارسی
String toPersianDigits(String input) {
  var output = input;
  for (var i = 0; i < 10; i++) {
    output = output.replaceAll('$i', _faDigits[i]);
  }
  return output;
}

/// تبدیل ارقام فارسی/عربی به لاتین (برای ورودی کاربر)
String toLatinDigits(String input) {
  var output = input;
  for (var i = 0; i < 10; i++) {
    output = output
        .replaceAll(_faDigits[i], '$i')
        .replaceAll(String.fromCharCode(0x0660 + i), '$i');
  }
  return output;
}

/// ۱۲۳۴۵۶۷ → ۱,۲۳۴,۵۶۷
String formatNumber(num value) {
  final String raw = value.toInt().toString();
  final bool negative = raw.startsWith('-');
  final String digits = negative ? raw.substring(1) : raw;
  final StringBuffer buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return toPersianDigits('${negative ? '-' : ''}$buffer');
}

/// مبلغ به تومان: «۱۲۰,۰۰۰ تومان»
String formatToman(int value) => '${formatNumber(value)} تومان';

/// جداکننده‌ی خودکار هزارگان برای فیلد مبلغ
///
/// فقط رقم‌ها نگه داشته می‌شوند (ارقام فارسی/عربی به لاتین تبدیل می‌شوند) و
/// هر سه رقم یک ویرگول گذاشته می‌شود: ۵۰۰۰۰۰ → 500,000
class ThousandsInputFormatter extends TextInputFormatter {
  const ThousandsInputFormatter({this.maxDigits = 15});

  /// بیشترین تعداد رقم مجاز تا مبلغ از محدوده‌ی int بیرون نزند
  final int maxDigits;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String digits = toLatinDigits(newValue.text).replaceAll(
      RegExp(r'[^0-9]'),
      '',
    );
    if (digits.length > maxDigits) digits = digits.substring(0, maxDigits);

    final StringBuffer buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    final String text = buffer.toString();

    // جای مکان‌نما را بر اساس تعداد رقم‌های قبل از آن پیدا می‌کنیم
    final int cursor = newValue.selection.baseOffset.clamp(
      0,
      newValue.text.length,
    );
    final int digitsBeforeCursor = toLatinDigits(
      newValue.text.substring(0, cursor),
    ).replaceAll(RegExp(r'[^0-9]'), '').length.clamp(0, digits.length);

    int offset = 0;
    var seen = 0;
    while (offset < text.length && seen < digitsBeforeCursor) {
      if (text[offset] != ',') seen++;
      offset++;
    }

    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}

/// فقط رقم نگه می‌دارد و ارقام فارسی/عربی را لاتین می‌کند
///
/// برای شماره پیگیری بانکی که نباید جداکننده داشته باشد.
class DigitsInputFormatter extends TextInputFormatter {
  const DigitsInputFormatter({this.maxLength = 32});

  final int maxLength;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String text = toLatinDigits(newValue.text).replaceAll(RegExp(r'[^0-9]'), '');
    if (text.length > maxLength) text = text.substring(0, maxLength);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// تبدیل متن ورودی کاربر به عدد (پشتیبانی از ارقام فارسی و جداکننده)
int? parseAmount(String input) {
  final String cleaned = toLatinDigits(input).replaceAll(RegExp(r'[^0-9]'), '');
  if (cleaned.isEmpty) return null;
  return int.tryParse(cleaned);
}
