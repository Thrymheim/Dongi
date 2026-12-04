// تست قالب‌بندی اعداد
import 'package:dongi/utils/format.dart';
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
}
