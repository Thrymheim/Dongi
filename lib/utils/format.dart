// توابع قالب‌بندی اعداد فارسی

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

/// تبدیل متن ورودی کاربر به عدد (پشتیبانی از ارقام فارسی و جداکننده)
int? parseAmount(String input) {
  final String cleaned = toLatinDigits(input).replaceAll(RegExp(r'[^0-9]'), '');
  if (cleaned.isEmpty) return null;
  return int.tryParse(cleaned);
}
