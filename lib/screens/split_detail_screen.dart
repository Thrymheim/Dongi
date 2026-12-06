// جزئیات یک دنگ مشترک: چک‌لیست پرداخت، شماره پیگیری و لینک اشتراکی
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../models/split_bill.dart';
import '../providers/split_bills_provider.dart';
import '../services/split_sync_service.dart';
import '../utils/format.dart';
import '../utils/jalali.dart';
import '../utils/split_messages.dart';
import '../utils/strings.dart';

class SplitDetailScreen extends ConsumerStatefulWidget {
  const SplitDetailScreen({super.key, required this.billId});

  final String billId;

  @override
  ConsumerState<SplitDetailScreen> createState() => _SplitDetailScreenState();
}

class _SplitDetailScreenState extends ConsumerState<SplitDetailScreen> {
  static const SplitSyncService _sync = SplitSyncService();
  static const Duration _refreshEvery = Duration(seconds: 15);

  Timer? _timer;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(_refreshEvery, (_) => _refresh(silent: true));
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh(silent: true));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  SplitBill? _current() {
    for (final SplitBill bill in ref.read(splitBillsProvider)) {
      if (bill.id == widget.billId) return bill;
    }
    return null;
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  /// گرفتن وضعیت تازه از سرور و ادغام با نسخه‌ی محلی
  Future<void> _refresh({bool silent = false}) async {
    final SplitBill? bill = _current();
    final String? token = bill?.syncToken;
    if (bill == null || token == null) return;

    try {
      final List<SplitParticipant> participants =
          await _sync.fetchParticipants(token);
      await ref
          .read(splitBillsProvider.notifier)
          .applyRemote(bill.id, participants);
    } catch (_) {
      if (!silent) _toast(AppStrings.splitSyncOffline);
    }
  }

  /// ساختن لینک روی سرور و باز کردن پنجره‌ی اشتراک‌گذاری
  Future<void> _createLink(SplitBill bill) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final String token = await _sync.publish(bill);
      await ref.read(splitBillsProvider.notifier).setSyncToken(bill.id, token);
      if (!mounted) return;
      await _shareLink(bill, token);
    } catch (_) {
      _toast(AppStrings.splitSyncError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _shareLink(SplitBill bill, String token) async {
    await Share.share(
      splitLinkMessage(bill, _sync.linkFor(token)),
      subject: splitShareSubject(bill),
    );
  }

  Future<void> _copyLink(String token) async {
    await Clipboard.setData(ClipboardData(text: _sync.linkFor(token)));
    _toast(AppStrings.splitSyncLinkCopied);
  }

  /// فرستادن تغییر یک نفر به سرور
  Future<void> _push(
    SplitBill bill,
    String participantId, {
    bool? paid,
    String? tracking,
    bool trackingChanged = false,
  }) async {
    final String? token = bill.syncToken;
    if (token == null) return;

    try {
      final List<SplitParticipant> participants = await _sync.updateParticipant(
        token,
        participantId,
        paid: paid,
        tracking: tracking,
        trackingChanged: trackingChanged,
      );
      await ref
          .read(splitBillsProvider.notifier)
          .applyRemote(bill.id, participants);
    } catch (_) {
      _toast(AppStrings.splitSyncOffline);
    }
  }

  Future<void> _togglePaid(
    SplitBill bill,
    SplitParticipant participant,
    bool paid,
  ) async {
    await ref
        .read(splitBillsProvider.notifier)
        .setPaid(bill.id, participant.id, paid);
    await _push(bill, participant.id, paid: paid);
  }

  Future<void> _delete(SplitBill bill) async {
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
    if (mounted) Navigator.of(context).pop();
  }

  /// پنجره‌ی ثبت شماره پیگیری بانکی
  Future<void> _editTracking(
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
                .pop(const _TrackingResult(null, clear: true)),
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
    if (!result.clear && result.value != null) {
      _toast(AppStrings.splitTrackingSaved);
    }
    await _push(
      bill,
      participant.id,
      tracking: result.value,
      trackingChanged: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final List<SplitBill> bills = ref.watch(splitBillsProvider);

    SplitBill? found;
    for (final SplitBill bill in bills) {
      if (bill.id == widget.billId) {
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
    final String? token = bill.syncToken;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.splitDetailTitle),
        actions: <Widget>[
          if (token != null)
            IconButton(
              onPressed: _busy ? null : () => _refresh(),
              icon: const Icon(Icons.sync_rounded),
              tooltip: AppStrings.splitSyncRefresh,
            ),
          IconButton(
            onPressed: () => _delete(bill),
            icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
            tooltip: AppStrings.splitDelete,
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: <Widget>[
            if (_busy) ...<Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: const LinearProgressIndicator(minHeight: 3),
              ),
              const SizedBox(height: 12),
            ],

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
                    if (token != null) ...<Widget>[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
                        decoration: BoxDecoration(
                          color: scheme.primary.withValues(alpha: 0.07),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: <Widget>[
                            Icon(
                              Icons.link_rounded,
                              size: 16,
                              color: scheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _sync.linkFor(token),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color:
                                      scheme.onSurface.withValues(alpha: 0.7),
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () => _copyLink(token),
                              icon: const Icon(Icons.copy_rounded, size: 18),
                              tooltip: AppStrings.splitSyncCopyLink,
                              visualDensity: VisualDensity.compact,
                            ),
                          ],
                        ),
                      ),
                    ],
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
                      onToggle: (bool paid) => _togglePaid(
                        bill,
                        bill.participants[i],
                        paid,
                      ),
                      onEditTracking: () => _editTracking(
                        bill,
                        bill.participants[i],
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 20),
            if (token == null)
              FilledButton.icon(
                onPressed: _busy ? null : () => _createLink(bill),
                icon: const Icon(Icons.link_rounded),
                label: const Text(AppStrings.splitSyncCreate),
              )
            else ...<Widget>[
              FilledButton.icon(
                onPressed: () => _shareLink(bill, token),
                icon: const Icon(Icons.ios_share_rounded),
                label: const Text(AppStrings.splitSyncSendLink),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _busy ? null : () => _refresh(),
                icon: const Icon(Icons.sync_rounded),
                label: const Text(AppStrings.splitSyncRefresh),
              ),
            ],
            const SizedBox(height: 12),
            Text(
              token == null
                  ? AppStrings.splitOfflineNote
                  : AppStrings.splitSyncNote,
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
  const _TrackingResult(this.value, {this.clear = false});

  final String? value;
  final bool clear;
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
