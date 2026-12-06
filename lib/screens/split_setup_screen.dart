// صفحه‌ی ساخت یک دنگ مشترک
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/split_bill.dart';
import '../providers/saved_players_provider.dart';
import '../providers/split_bills_provider.dart';
import '../utils/format.dart';
import '../utils/strings.dart';
import 'split_detail_screen.dart';

class SplitSetupScreen extends ConsumerStatefulWidget {
  const SplitSetupScreen({super.key});

  @override
  ConsumerState<SplitSetupScreen> createState() => _SplitSetupScreenState();
}

class _SplitSetupScreenState extends ConsumerState<SplitSetupScreen> {
  static const int _minPeople = 2;
  static const int _maxPeople = 10;

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final List<TextEditingController> _names = <TextEditingController>[];

  String? _error;

  @override
  void initState() {
    super.initState();
    _resize(_minPeople);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    for (final TextEditingController controller in _names) {
      controller.dispose();
    }
    super.dispose();
  }

  /// هم‌اندازه کردن لیست فیلدهای اسم با تعداد نفرات
  void _resize(int count) {
    while (_names.length > count) {
      _names.removeLast().dispose();
    }
    while (_names.length < count) {
      _names.add(TextEditingController());
    }
  }

  void _changeCount(int next) {
    final int clamped = next.clamp(_minPeople, _maxPeople);
    if (clamped == _names.length) return;
    setState(() {
      _resize(clamped);
      _error = null;
    });
  }

  Future<void> _create() async {
    final int? total = parseAmount(_amountController.text);
    if (total == null || total <= 0) {
      setState(() => _error = AppStrings.splitTotalError);
      return;
    }

    final List<String> names = _names
        .map((TextEditingController controller) => controller.text.trim())
        .toList();

    if (names.any((String name) => name.isEmpty)) {
      setState(() => _error = AppStrings.splitNamesError);
      return;
    }

    final Set<String> unique = <String>{};
    for (final String name in names) {
      if (!unique.add(name.toLowerCase())) {
        setState(() => _error = AppStrings.duplicateNameError);
        return;
      }
    }

    for (final String name in names) {
      await ref.read(savedPlayersProvider.notifier).add(name);
    }

    final SplitBill bill = await ref.read(splitBillsProvider.notifier).create(
          title: _titleController.text,
          total: total,
          names: names,
        );
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => SplitDetailScreen(billId: bill.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final int? total = parseAmount(_amountController.text);
    final bool hasAmount = total != null && total > 0;
    final List<int> previewShares =
        hasAmount ? splitAmount(total, _names.length) : const <int>[];

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.splitNewBill)),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                children: <Widget>[
                  TextField(
                    controller: _titleController,
                    maxLength: 24,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: AppStrings.splitTitleLabel,
                      hintText: AppStrings.splitTitleHint,
                      counterText: '',
                      prefixIcon: Icon(Icons.restaurant_menu_rounded),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    inputFormatters: const <TextInputFormatter>[
                      ThousandsInputFormatter(),
                    ],
                    onChanged: (_) => setState(() => _error = null),
                    decoration: const InputDecoration(
                      labelText: AppStrings.splitTotalLabel,
                      hintText: AppStrings.splitTotalHint,
                      prefixIcon: Icon(Icons.payments_outlined),
                    ),
                  ),

                  // پیش‌نمایش سهم هر نفر
                  if (hasAmount) ...<Widget>[
                    const SizedBox(height: 14),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              AppStrings.splitPerPerson,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: scheme.onSurface.withValues(alpha: 0.6),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              previewShares.first == previewShares.last
                                  ? formatToman(previewShares.first)
                                  : '${formatNumber(previewShares.first)} تا '
                                      '${formatToman(previewShares.last)}',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                color: scheme.primary,
                              ),
                            ),
                            if (previewShares.first != previewShares.last) ...<Widget>[
                              const SizedBox(height: 6),
                              Text(
                                AppStrings.splitRoundNote,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  height: 1.6,
                                  color:
                                      scheme.onSurface.withValues(alpha: 0.55),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 22),

                  // تعداد نفرات
                  Row(
                    children: <Widget>[
                      const Text(
                        AppStrings.splitPeopleLabel,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                      const Spacer(),
                      IconButton.filledTonal(
                        onPressed: _names.length > _minPeople
                            ? () => _changeCount(_names.length - 1)
                            : null,
                        icon: const Icon(Icons.remove_rounded),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Text(
                          formatNumber(_names.length),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton.filledTonal(
                        onPressed: _names.length < _maxPeople
                            ? () => _changeCount(_names.length + 1)
                            : null,
                        icon: const Icon(Icons.add_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // اسم نفرات
                  for (var i = 0; i < _names.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: TextField(
                        controller: _names[i],
                        maxLength: 20,
                        textInputAction: TextInputAction.next,
                        onChanged: (_) {
                          if (_error != null) setState(() => _error = null);
                        },
                        decoration: InputDecoration(
                          hintText:
                              '${AppStrings.splitPersonLabel} ${formatNumber(i + 1)}',
                          counterText: '',
                          prefixIcon: const Icon(
                            Icons.person_outline_rounded,
                          ),
                        ),
                      ),
                    ),

                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Row(
                        children: <Widget>[
                          Icon(
                            Icons.error_outline_rounded,
                            size: 17,
                            color: scheme.error,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              _error!,
                              style: TextStyle(
                                color: scheme.error,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: FilledButton.icon(
                onPressed: _create,
                icon: const Icon(Icons.receipt_long_rounded),
                label: const Text(AppStrings.splitCreate),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
