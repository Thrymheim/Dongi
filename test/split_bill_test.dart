import 'package:dongi/models/split_bill.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('splitAmount', () {
    test('تقسیم مساوی', () {
      expect(splitAmount(1200, 4), <int>[300, 300, 300, 300]);
    });

    test('باقی‌مانده بین نفرات اول پخش می‌شود', () {
      expect(splitAmount(1000, 3), <int>[334, 333, 333]);
    });

    test('جمع سهم‌ها دقیقاً برابر مبلغ کل است', () {
      for (var total = 0; total < 250; total++) {
        for (var count = 1; count <= 10; count++) {
          final List<int> shares = splitAmount(total, count);
          expect(shares.length, count);
          expect(shares.fold<int>(0, (int a, int b) => a + b), total);
        }
      }
    });

    test('بدون نفر سهمی ندارد', () {
      expect(splitAmount(1000, 0), isEmpty);
    });
  });

  group('SplitBill', () {
    test('ساخت، تیک زدن و شماره پیگیری', () {
      final SplitBill bill = SplitBill.create(
        title: 'شام',
        total: 900000,
        names: <String>['مازیار', 'رضا', 'سارا'],
      );

      expect(bill.participants.length, 3);
      expect(bill.title, 'شام');
      expect(bill.paidCount, 0);
      expect(bill.collectedAmount, 0);
      expect(bill.remainingAmount, 900000);
      expect(bill.evenShares, isTrue);

      final String id = bill.participants.first.id;
      final SplitBill paid = bill.setPaid(id, true);
      expect(paid.paidCount, 1);
      expect(paid.allPaid, isFalse);
      expect(paid.collectedAmount, paid.participants.first.share);
      expect(paid.remainingAmount, 900000 - paid.participants.first.share);
      expect(paid.participants.first.paidAt, isNotNull);

      final SplitBill tracked = paid.setTracking(id, '12345');
      expect(tracked.participants.first.trackingNo, '12345');
      expect(tracked.setTracking(id, '  ').participants.first.trackingNo, isNull);

      final SplitBill unpaid = paid.setPaid(id, false);
      expect(unpaid.paidCount, 0);
      expect(unpaid.participants.first.paidAt, isNull);
      // شماره پیگیری با برداشتن تیک پاک نمی‌شود
      expect(tracked.setPaid(id, false).participants.first.trackingNo, '12345');
    });

    test('تیک همه یعنی allPaid', () {
      SplitBill bill = SplitBill.create(
        title: 'کافه',
        total: 75000,
        names: <String>['الف', 'ب'],
      );
      for (final SplitParticipant participant in bill.participants) {
        bill = bill.setPaid(participant.id, true);
      }
      expect(bill.allPaid, isTrue);
      expect(bill.remainingAmount, 0);
    });

    test('تقسیم نامساوی یک تومان اختلاف می‌دهد', () {
      final SplitBill bill = SplitBill.create(
        title: '',
        total: 1000,
        names: <String>['الف', 'ب', 'ج'],
      );

      expect(bill.title, 'دنگ');
      expect(bill.evenShares, isFalse);
      expect(bill.minShare, 333);
      expect(bill.maxShare, 334);
      expect(
        bill.participants.fold<int>(0, (int s, SplitParticipant p) => s + p.share),
        1000,
      );
    });

    test('تبدیل به JSON و برگشت', () {
      final SplitBill bill = SplitBill.create(
        title: 'کافه',
        total: 75000,
        names: <String>['الف', 'ب'],
      );
      final SplitBill copy = SplitBill.fromJson(bill.toJson());

      expect(copy.id, bill.id);
      expect(copy.title, 'کافه');
      expect(copy.total, 75000);
      expect(copy.participants.length, 2);
      expect(copy.participants.first.share, bill.participants.first.share);
      expect(copy.participants.first.id, bill.participants.first.id);
      expect(copy.syncToken, isNull);

      final SplitBill linked = bill.copyWith(syncToken: 'abc123');
      expect(SplitBill.fromJson(linked.toJson()).syncToken, 'abc123');
    });
  });
}
