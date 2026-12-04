// تبدیل تاریخ میلادی به شمسی (هجری خورشیدی)
// پیاده‌سازی الگوریتم استاندارد جلالی، بدون وابستگی به پکیج بیرونی.
// مرجع محاسبات: الگوریتم مشهور jalaali (بر پایه‌ی چرخه‌ی ۳۳ ساله)

/// تاریخ شمسی
class JalaliDate {
  final int year;
  final int month;
  final int day;

  const JalaliDate(this.year, this.month, this.day);

  /// نام ماه‌های شمسی
  static const List<String> monthNames = <String>[
    'فروردین',
    'اردیبهشت',
    'خرداد',
    'تیر',
    'مرداد',
    'شهریور',
    'مهر',
    'آبان',
    'آذر',
    'دی',
    'بهمن',
    'اسفند',
  ];

  /// تبدیل از تاریخ میلادی
  factory JalaliDate.fromDateTime(DateTime date) {
    final (int jy, int jm, int jd) = _toJalali(date.year, date.month, date.day);
    return JalaliDate(jy, jm, jd);
  }

  /// تاریخ امروز
  factory JalaliDate.now() => JalaliDate.fromDateTime(DateTime.now());

  /// ۱۴۰۵/۰۹/۱۳
  String get formatted => '$year/${_two(month)}/${_two(day)}';

  /// ۱۳ آذر ۱۴۰۵
  String get longFormatted => '$day ${monthNames[month - 1]} $year';

  /// تعداد روزهای این ماه
  int get monthLength => month <= 6 ? 31 : (month <= 11 ? 30 : (isLeapYear ? 30 : 29));

  /// آیا سال کبیسه است
  bool get isLeapYear => _isLeapJalaliYear(year);

  @override
  String toString() => formatted;

  static String _two(int value) => value < 10 ? '0$value' : '$value';
}

bool _isLeapJalaliYear(int jy) => _jalCal(jy).$1 == 0;

// ---------------------------------------------------------------------------
// توابع کمکی محاسبات
// ---------------------------------------------------------------------------

/// تقسیم صحیح (به سمت صفر) مثل رفتار الگوریتم اصلی
int _div(int a, int b) => (a / b).truncate();

/// باقیمانده با علامت مقسوم (همان رفتار الگوریتم اصلی)
int _mod(int a, int b) => a - b * _div(a, b);

/// شماره‌ی روز جولیَن از تاریخ میلادی
int _g2d(int gy, int gm, int gd) {
  var d = _div((gy + _div(gm - 8, 6) + 100100) * 1461, 4) +
      _div(153 * _mod(gm + 9, 12) + 2, 5) +
      gd -
      34840408;
  d = d - _div(_div(gy + 100100 + _div(gm - 8, 6), 100) * 3, 4) + 752;
  return d;
}

/// تاریخ میلادی از شماره‌ی روز جولیَن
(int, int, int) _d2g(int jdn) {
  var j = 4 * jdn + 139361631;
  j = j + _div(_div(4 * jdn + 183187720, 146097) * 3, 4) * 4 - 3908;
  final int i = _div(_mod(j, 1461), 4) * 5 + 308;
  final int gd = _div(_mod(i, 153), 5) + 1;
  final int gm = _mod(_div(i, 153), 12) + 1;
  final int gy = _div(j, 1461) - 100100 + _div(8 - gm, 6);
  return (gy, gm, gd);
}

/// تاریخ شمسی از شماره‌ی روز جولیَن
(int, int, int) _d2j(int jdn) {
  final (int gy, _, _) = _d2g(jdn);
  var jy = gy - 621;
  final int leap = _jalCal(jy).$1;
  final int march = _jalCal(jy).$2;
  final int jdn1f = _g2d(gy, 3, march);
  var k = jdn - jdn1f;
  if (k >= 0) {
    if (k <= 185) {
      final int jm = 1 + _div(k, 31);
      final int jd = _mod(k, 31) + 1;
      return (jy, jm, jd);
    }
    k -= 186;
  } else {
    jy -= 1;
    k += 179;
    if (leap == 1) k += 1;
  }
  final int jm = 7 + _div(k, 30);
  final int jd = _mod(k, 30) + 1;
  return (jy, jm, jd);
}

/// اطلاعات تقویم شمسی برای یک سال: (وضعیت کبیسه، روز شروع فروردین در مارس)
(int, int) _jalCal(int jy) {
  const List<int> breaks = <int>[
    -61, 9, 38, 199, 426, 686, 756, 818, 1111, 1181,
    1210, 1635, 2060, 2097, 2192, 2262, 2324, 2394, 2456, 3178,
  ];
  final int gy = jy + 621;
  var leapJ = -14;
  var jp = breaks[0];
  if (jy < jp || jy >= breaks[breaks.length - 1]) {
    throw ArgumentError('سال شمسی خارج از محدوده‌ی پشتیبانی‌شده است: $jy');
  }

  var jump = 0;
  for (var i = 1; i < breaks.length; i++) {
    final int jm = breaks[i];
    jump = jm - jp;
    if (jy < jm) break;
    leapJ = leapJ + _div(jump, 33) * 8 + _div(_mod(jump, 33), 4);
    jp = jm;
  }

  var n = jy - jp;
  leapJ = leapJ + _div(n, 33) * 8 + _div(_mod(n, 33) + 3, 4);
  if (_mod(jump, 33) == 4 && jump - n == 4) leapJ += 1;

  final int leapG = _div(gy, 4) - _div((_div(gy, 100) + 1) * 3, 4) - 150;
  final int march = 20 + leapJ - leapG;

  if (jump - n < 6) n = n - jump + _div(jump + 4, 33) * 33;
  var leap = _mod(_mod(n + 1, 33) - 1, 4);
  if (leap == -1) leap = 4;
  return (leap, march);
}

(int, int, int) _toJalali(int gy, int gm, int gd) => _d2j(_g2d(gy, gm, gd));
