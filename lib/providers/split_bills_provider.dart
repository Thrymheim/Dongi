// دنگ‌های مشترک — لیست، ساخت و به‌روزرسانی وضعیت پرداخت
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/split_bill.dart';
import '../services/storage_service.dart';
import 'storage_provider.dart';

class SplitBillsNotifier extends StateNotifier<List<SplitBill>> {
  SplitBillsNotifier(this._storage) : super(_storage.bills);

  final StorageService _storage;

  Future<void> _save(List<SplitBill> next) async {
    await _storage.setBills(next);
    state = next;
  }

  /// ساخت دنگ جدید؛ جدیدترین‌ها اول لیست می‌آیند
  Future<SplitBill> create({
    required String title,
    required int total,
    required List<String> names,
    DateTime? date,
  }) async {
    final SplitBill bill = SplitBill.create(
      title: title,
      total: total,
      names: names,
      date: date,
    );
    await _save(<SplitBill>[bill, ...state]);
    return bill;
  }

  Future<void> _update(String billId, SplitBill Function(SplitBill) change) =>
      _save(<SplitBill>[
        for (final SplitBill bill in state)
          bill.id == billId ? change(bill) : bill,
      ]);

  Future<void> setPaid(String billId, String participantId, bool paid) =>
      _update(billId, (SplitBill bill) => bill.setPaid(participantId, paid));

  Future<void> setTracking(
    String billId,
    String participantId,
    String? trackingNo,
  ) =>
      _update(
        billId,
        (SplitBill bill) => bill.setTracking(participantId, trackingNo),
      );

  Future<void> remove(String billId) => _save(
        state.where((SplitBill bill) => bill.id != billId).toList(),
      );
}

final StateNotifierProvider<SplitBillsNotifier, List<SplitBill>>
    splitBillsProvider =
    StateNotifierProvider<SplitBillsNotifier, List<SplitBill>>(
  (ref) => SplitBillsNotifier(ref.read(storageServiceProvider)),
);
