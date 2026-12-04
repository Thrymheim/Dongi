// ریاضیات چرخ — جدا از UI تا قابل تست باشد
import 'dart:math' as math;

const double twoPi = 2 * math.pi;

/// نرمال‌سازی زاویه به بازه‌ی [0, 2π)
double normalizeAngle(double angle) {
  final double result = angle % twoPi;
  return result < 0 ? result + twoPi : result;
}

/// زاویه‌ی هر قسمت چرخ
double sectorSweep(int sectorCount) => twoPi / sectorCount;

/// ایندکس قسمتی که در لحظه‌ی داده‌شده زیر اشاره‌گر (بالای چرخ) است.
///
/// قسمت i با زاویه‌ی صفر دقیقاً زیر اشاره‌گر قرار می‌گیرد و هر قسمت
/// به اندازه‌ی [sectorSweep] در جهت عقربه‌های ساعت جلو می‌رود.
int indexAtPointer(double rotation, int sectorCount) {
  if (sectorCount <= 0) return 0;
  final double sweep = sectorSweep(sectorCount);
  final double raw = (-normalizeAngle(rotation) / sweep).roundToDouble();
  return (raw.toInt() % sectorCount + sectorCount) % sectorCount;
}

/// زاویه‌ی مقصدی که چرخ را دقیقاً روی قسمت [index] متوقف می‌کند.
///
/// [extraTurns] تعداد دورهای کامل اضافه است تا چرخش هیجان‌انگیز باشد.
double resolveTargetRotation({
  required double currentRotation,
  required int index,
  required int sectorCount,
  int extraTurns = 6,
}) {
  final double sweep = sectorSweep(sectorCount);
  final double desired = normalizeAngle(-index * sweep);
  final double current = normalizeAngle(currentRotation);
  final double delta = normalizeAngle(desired - current);
  return currentRotation + extraTurns * twoPi + delta;
}

/// زاویه‌ی شروع رسم قسمت‌ها به‌طوری که قسمت صفر زیر اشاره‌گر باشد.
double paintStartAngle(double rotation, int sectorCount) =>
    -math.pi / 2 - sectorSweep(sectorCount) / 2 + rotation;

/// انتخاب تصادفی امن از بین ایندکس‌های مجاز
int pickIndex(math.Random random, List<int> candidates) =>
    candidates[random.nextInt(candidates.length)];
