// تست منطق ریاضی چرخ
import 'package:dongi/logic/spin_math.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('indexAtPointer', () {
    test('در زاویه‌ی صفر قسمت اول زیر اشاره‌گر است', () {
      expect(indexAtPointer(0, 4), 0);
      expect(indexAtPointer(0, 8), 0);
    });

    test('یک قسمت چرخش کامل، قسمت بعدی را زیر اشاره‌گر می‌آورد', () {
      for (var n = 2; n <= 8; n++) {
        final double sweep = sectorSweep(n);
        for (var i = 0; i < n; i++) {
          expect(indexAtPointer(-i * sweep, n), i);
        }
      }
    });

    test('زاویه‌های بزرگ و منفی هم درست解读 می‌شوند', () {
      expect(indexAtPointer(-twoPi, 4), 0);
      expect(indexAtPointer(twoPi * 10, 4), 0);
    });
  });

  group('resolveTargetRotation', () {
    test('چرخ دقیقاً روی قسمت انتخاب‌شده متوقف می‌شود', () {
      for (var n = 2; n <= 8; n++) {
        for (var i = 0; i < n; i++) {
          final double target = resolveTargetRotation(
            currentRotation: 0,
            index: i,
            sectorCount: n,
          );
          expect(indexAtPointer(target, n), i,
              reason: 'n=$n index=$i');
        }
      }
    });

    test('از هر زاویه‌ی فعلی هم درست کار می‌کند', () {
      for (final double current in <double>[0.3, 1.9, 5.5, 12.7]) {
        for (var n = 2; n <= 8; n++) {
          for (var i = 0; i < n; i++) {
            final double target = resolveTargetRotation(
              currentRotation: current,
              index: i,
              sectorCount: n,
            );
            expect(indexAtPointer(target, n), i);
          }
        }
      }
    });

    test('حداقل تعداد دورهای درخواستی به جلو می‌چرخد', () {
      final double target = resolveTargetRotation(
        currentRotation: 0,
        index: 0,
        sectorCount: 4,
        extraTurns: 6,
      );
      expect(target, greaterThanOrEqualTo(6 * twoPi));
    });
  });

  group('normalizeAngle', () {
    test('همیشه مقداری در بازه‌ی صفر تا ۲π می‌دهد', () {
      for (final double angle in <double>[-20, -1, 0, 3, 7, 100]) {
        final double normalized = normalizeAngle(angle);
        expect(normalized, greaterThanOrEqualTo(0));
        expect(normalized, lessThan(twoPi));
      }
    });
  });
}
