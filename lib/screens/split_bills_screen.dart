// لیست دنگ‌های مشترک
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/split_bill.dart';
import '../providers/split_bills_provider.dart';
import '../utils/format.dart';
import '../utils/jalali.dart';
import '../utils/strings.dart';
import 'split_detail_screen.dart';
import 'split_setup_screen.dart';

class SplitBillsScreen extends ConsumerWidget {
  const SplitBillsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final List<SplitBill> bills = ref.watch(splitBillsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.splitBillsTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const SplitSetupScreen()),
        ),
        icon: const Icon(Icons.add_rounded),
        label: const Text(AppStrings.splitNewBill),
      ),
      body: SafeArea(
        child: bills.isEmpty
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.receipt_long_rounded,
                      size: 72,
                      color: scheme.onSurface.withValues(alpha: 0.25),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      AppStrings.splitNoBills,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      AppStrings.splitNoBillsHint,
                      style: TextStyle(
                        fontSize: 13,
                        color: scheme.onSurface.withValues(alpha: 0.5),
                      ),
                    ),
                  ],
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
                itemCount: bills.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (BuildContext context, int index) {
                  final SplitBill bill = bills[index];
                  return _BillCard(
                    bill: bill,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => SplitDetailScreen(billId: bill.id),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class _BillCard extends StatelessWidget {
  const _BillCard({required this.bill, required this.onTap});

  final SplitBill bill;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final JalaliDate date = JalaliDate.fromDateTime(bill.date);
    final double progress =
        bill.peopleCount == 0 ? 0 : bill.paidCount / bill.peopleCount;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      bill.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    formatToman(bill.total),
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: scheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${date.longFormatted} • '
                '${AppStrings.splitPaidCount}: '
                '${formatNumber(bill.paidCount)} از ${formatNumber(bill.peopleCount)}',
                style: TextStyle(
                  fontSize: 12,
                  color: scheme.onSurface.withValues(alpha: 0.55),
                ),
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 7,
                  backgroundColor:
                      scheme.onSurface.withValues(alpha: 0.08),
                ),
              ),
              if (bill.allPaid) ...<Widget>[
                const SizedBox(height: 8),
                Text(
                  AppStrings.splitAllPaid,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: scheme.primary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
