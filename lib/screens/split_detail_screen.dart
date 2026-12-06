// جزئیات یک دنگ مشترک: چک‌لیست پرداخت، شماره پیگیری و اشتراک‌گذاری
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../models/split_bill.dart';
import '../providers/split_bills_provider.dart';
import '../utils/format.dart';
import '../utils/jalali.dart';
import '../utils/split_messages.dart';
import '../utils/strings.dart';

class SplitDetailScreen extends ConsumerWidget {
  const SplitDetailScreen({super.key, required this.billId});

  final String billId;

  Future<void> _share(SplitBill bill) async {
    await Share.share(
      splitShareMessage(bill),
      subject: splitShareSubject(bill),
    );
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    SplitBill bill,
  ) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text(AppStrings.splitDelete),
        content: const Text(AppStrings.splitDeleteConfirm),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(AppStrings.confirm),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await ref.read(splitBillsProvider.notifier).remove(bill.id);
    if (context.mounted) Navigator.of(context).pop();
  }

  /// پنجره‌ی ثبت شماره پیگیری بانکی
  Future<void> _editTracking(
    BuildContext context,
    WidgetRef ref,
    SplitBill bill,
    SplitParticipant participant,
  ) async {
    final TextEditingController controller = TextEditingController(
      text: participant.trackingNo ?? '',
    );

    final _TrackingResult? result = await showDialog<_TrackingResult>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text(AppStrings.splitTracking),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: const <TextInputFormatter>[
            DigitsInputFormatter(),
          ],
          decoration: const InputDecoration(
            hintText: AppStrings.splitTrackingHint,
            counterText: '',
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext)
                .pop(const _TrackingResult(null)),
            child: const Text(AppStrings.splitClearTracking),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(
              _TrackingResult(controller.text.trim()),
            ),
            child: const Text(AppStrings.save),
          ),
        ],
      ),
    );

    controller.dispose();
    if (result == null) return;

    await ref
        .read(splitBillsProvider.notifier)
        .setTracking(bill.id, participant.id, result.value);
    if (context.mounted && result.value != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.splitTrackingSaved)),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final List<SplitBill> bills = ref.watch(splitBillsProvider);

    SplitBill? found;
    for (final SplitBill bill in bills) {
      if (bill.id == billId) {
        found = bill;
        break;
      }
    }
    if (found == null) {
      return Scaffold(appBar: AppBar(), body: const SizedBox.shrink());
    }
    final SplitBill bill = found;
    final JalaliDate date = JalaliDate.fromDateTime(bill.date);
    final double progress =
        bill.peopleCount == 0 ? 0 : bill.paidCount / bill.peopleCount;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.splitDetailTitle),
        actions: <Widget>[
          IconButton(
            onPressed: () => _delete(context, ref, bill),
            icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
            tooltip: AppStrings.splitDelete,
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: <Widget>[
            // خلاصه
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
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
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Text(
                          formatToman(bill.total),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: scheme.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      date.longFormatted,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: scheme.onSurface.withValues(alpha: 0.55),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _MiniStat(
                            label: AppStrings.splitPerPerson,
                            value: splitShareText(bill),
                          ),
                        ),
                        Expanded(
                          child: _MiniStat(
                            label: AppStrings.splitPaidCount,
                            value: '${formatNumber(bill.paidCount)} از '
                                '${formatNumber(bill.peopleCount)}',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        backgroundColor:
                            scheme.onSurface.withValues(alpha: 0.08),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _MiniStat(
                            label: AppStrings.splitCollected,
                            value: formatToman(bill.collectedAmount),
                          ),
                        ),
                        Expanded(
                          child: _MiniStat(
                            label: AppStrings.splitRemaining,
                            value: formatToman(bill.remainingAmount),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),
            Row(
              children: <Widget>[
                const Text(
                  AppStrings.splitChecklist,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                if (bill.allPaid)
                  Text(
                    AppStrings.splitAllPaid,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: scheme.primary,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Card(
              child: Column(
                children: <Widget>[
                  for (var i = 0; i < bill.participants.length; i++) ...<Widget>[
                    if (i > 0) const Divider(height: 1),
                    _ParticipantTile(
                      participant: bill.participants[i],
                      onToggle: (bool paid) => ref
                          .read(splitBillsProvider.notifier)
                          .setPaid(bill.id, bill.participants[i].id, paid),
                      onEditTracking: () => _editTracking(
                        context,
                        ref,
                        bill,
                        bill.participants[i],
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () => _share(bill),
              icon: const Icon(Icons.ios_share_rounded),
              label: const Text(AppStrings.splitShareButton),
            ),
            const SizedBox(height: 12),
            Text(
              AppStrings.splitOfflineNote,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11.5,
                height: 1.6,
                color: scheme.onSurface.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrackingResult {
  const _TrackingResult(this.value);

  final String? value;
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            color: scheme.onSurface.withValues(alpha: 0.55),
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _ParticipantTile extends StatelessWidget {
  const _ParticipantTile({
    required this.participant,
    required this.onToggle,
    required this.onEditTracking,
  });

  final SplitParticipant participant;
  final ValueChanged<bool> onToggle;
  final VoidCallback onEditTracking;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final String? tracking = participant.trackingNo;

    return ListTile(
      onTap: onEditTracking,
      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      leading: Checkbox(
        value: participant.paid,
        onChanged: (bool? value) => onToggle(value ?? false),
        shape: const CircleBorder(),
      ),
      title: Text(
        participant.name,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: participant.paid ? scheme.primary : null,
        ),
      ),
      subtitle: Text(
        participant.paid
            ? (tracking == null
                ? AppStrings.splitNoTracking
                : '${AppStrings.splitTracking}: $tracking')
            : AppStrings.splitUnpaid,
        style: TextStyle(
          fontSize: 12,
          color: scheme.onSurface.withValues(alpha: 0.55),
        ),
      ),
      trailing: Text(
        formatToman(participant.share),
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
    );
  }
}
