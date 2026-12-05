// تست قالب‌بندی اعداد
import 'package:dongi/utils/format.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('جداکننده‌ی هزارگان و ارقام فارسی', () {
    expect(formatNumber(0), '۰');
    expect(formatNumber(999), '۹۹۹');
    expect(formatNumber(1000), '۱,۰۰۰');
    expect(formatNumber(1234567), '۱,۲۳۴,۵۶۷');
  });

  test('مبلغ با واحد تومان', () {
    expect(formatToman(500000), '۵۰۰,۰۰۰ تومان');
  });

  test('تبدیل ورودی فارسی به عدد', () {
    expect(parseAmount('۵۰۰,۰۰۰'), 500000);
    expect(parseAmount('123456'), 123456);
    expect(parseAmount(''), isNull);
    expect(parseAmount('abc'), isNull);
  });

  test('تبدیل ارقام', () {
    expect(toLatinDigits('۱۲۳'), '123');
    expect(toPersianDigits('123'), '۱۲۳');
  });

  test('ویرگول خودکار هر سه رقم در ورودی مبلغ', () {
    const ThousandsInputFormatter formatter = ThousandsInputFormatter();

    TextEditingValue type(String text) => formatter.formatEditUpdate(
      TextEditingValue.empty,
      TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      ),
    );

    expect(type('5').text, '5');
    expect(type('5000').text, '5,000');
    expect(type('5000000').text, '5,000,000');
    expect(type('۵۰۰').text, '500');
    expect(type('۵۰۰,۰۰۰').text, '500,000');
    // نقطه و فاصله و ویرگول فارسی نباید مبلغ را خراب کنند
    expect(type('500.000.0').text, '5,000,000');
    expect(type('500٬000').text, '500,000');
    expect(parseAmount(type('۵,۰۰۰,۰۰۰').text), 5000000);
  });
}
