// تست تبدیل تاریخ شمسی
import 'package:dongi/utils/jalali.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('تبدیل تاریخ میلادی به شمسی', () {
    test('نوروزها', () {
      expect(JalaliDate.fromDateTime(DateTime(2021, 3, 21)).formatted, '1400/01/01');
      expect(JalaliDate.fromDateTime(DateTime(2024, 3, 20)).formatted, '1403/01/01');
      expect(JalaliDate.fromDateTime(DateTime(2025, 3, 21)).formatted, '1404/01/01');
    });

    test('آخرین روز سال کبیسه', () {
      expect(JalaliDate.fromDateTime(DateTime(2025, 3, 20)).formatted, '1403/12/30');
    });

    test('تاریخ‌های مرجع', () {
      expect(JalaliDate.fromDateTime(DateTime(2000, 1, 1)).formatted, '1378/10/11');
      expect(JalaliDate.fromDateTime(DateTime(1979, 2, 11)).formatted, '1357/11/22');
      expect(JalaliDate.fromDateTime(DateTime(2026, 12, 4)).formatted, '1405/09/13');
    });
  });

  group('طول ماه و کبیسه', () {
    test('شش ماه اول ۳۱ روز است', () {
      for (var month = 1; month <= 6; month++) {
        expect(JalaliDate(1404, month, 1).monthLength, 31);
      }
    });

    test('ماه‌های ۷ تا ۱۱ سی روزه‌اند', () {
      for (var month = 7; month <= 11; month++) {
        expect(JalaliDate(1404, month, 1).monthLength, 30);
      }
    });

    test('اسفند در سال کبیسه ۳۰ روز است', () {
      expect(JalaliDate(1403, 12, 1).isLeapYear, isTrue);
      expect(JalaliDate(1403, 12, 1).monthLength, 30);
      expect(JalaliDate(1404, 12, 1).isLeapYear, isFalse);
      expect(JalaliDate(1404, 12, 1).monthLength, 29);
    });

    test('کبیسه‌های شناخته‌شده', () {
      for (final int year in <int>[1370, 1375, 1379, 1383, 1387, 1391, 1395, 1399, 1403]) {
        expect(JalaliDate(year, 1, 1).isLeapYear, isTrue, reason: '$year');
      }
      for (final int year in <int>[1400, 1401, 1402, 1404, 1405]) {
        expect(JalaliDate(year, 1, 1).isLeapYear, isFalse, reason: '$year');
      }
    });
  });

  test('نمایش طولانی تاریخ', () {
    expect(JalaliDate(1405, 9, 13).longFormatted, '13 آذر 1405');
  });
}
