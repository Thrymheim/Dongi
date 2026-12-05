// پیش‌نمایش، انتخاب سبک و ارسال کارت نتیجه
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/game_record.dart';
import '../models/share_card_style.dart';
import '../providers/settings_provider.dart';
import '../services/share_card_service.dart';
import '../utils/share_messages.dart';
import '../utils/strings.dart';
import '../widgets/share_card.dart';

class ShareCardSheet extends ConsumerStatefulWidget {
  final GameRecord record;

  const ShareCardSheet({super.key, required this.record});

  static Future<void> show(BuildContext context, GameRecord record) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext _) => ShareCardSheet(record: record),
    );
  }

  @override
  ConsumerState<ShareCardSheet> createState() => _ShareCardSheetState();
}

class _ShareCardSheetState extends ConsumerState<ShareCardSheet> {
  final GlobalKey _cardKey = GlobalKey();
  final ShareCardService _service = const ShareCardService();

  late final String _message;
  bool _story = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _message = randomShareMessage(widget.record);
  }

  ShareCardStyle get _style => ref.watch(settingsProvider).shareCardStyle;

  Future<void> _run({required bool toGallery}) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      // اجازه بده فریم فعلی کامل رسم شود تا تصویر خالی نباشد
      await WidgetsBinding.instance.endOfFrame;
      await Future<void>.delayed(const Duration(milliseconds: 24));

      final Uint8List? bytes = await _service.capture(_cardKey);
      if (bytes == null) throw StateError('share card capture failed');

      final File file = await _service.writeTempFile(bytes);

      if (toGallery) {
        final bool saved = await _service.saveToGallery(file);
        if (!mounted) return;
        _showMessage(
          saved ? AppStrings.cardSaved : AppStrings.cardSaveDenied,
        );
      } else {
        await _service.share(file, text: _message);
      }
    } catch (_) {
      if (!mounted) return;
      _showMessage(AppStrings.cardError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final ShareCardStyle style = _style;
    final double previewHeight = _story ? 330 : 260;

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.94,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                AppStrings.shareCardTitle,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 2),
              Text(
                AppStrings.shareCardHint,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: scheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
              const SizedBox(height: 14),

              // پیش‌نمایش کارت
              SizedBox(
                height: previewHeight,
                width: double.infinity,
                child: FittedBox(
                  fit: BoxFit.contain,
                  child: RepaintBoundary(
                    key: _cardKey,
                    child: ShareCard(
                      record: widget.record,
                      style: style,
                      message: _message,
                      story: _story,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // نسبت تصویر
              Row(
                children: <Widget>[
                  Expanded(
                    child: _OptionChip(
                      label: AppStrings.cardSquare,
                      selected: !_story,
                      onTap: () => setState(() => _story = false),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _OptionChip(
                      label: AppStrings.cardStory,
                      selected: _story,
                      onTap: () => setState(() => _story = true),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // سبک رنگی
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  for (final ShareCardStyle item in ShareCardStyle.values)
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          left: item == ShareCardStyle.values.last ? 0 : 8,
                        ),
                        child: _StyleOption(
                          style: item,
                          selected: item == style,
                          onTap: () => ref
                              .read(settingsProvider.notifier)
                              .setShareCardStyle(item),
                        ),
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 18),
              if (_busy) ...<Widget>[
                const LinearProgressIndicator(minHeight: 3),
                const SizedBox(height: 8),
                Text(
                  AppStrings.cardBuilding,
                  style: TextStyle(
                    fontSize: 12,
                    color: scheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
                const SizedBox(height: 6),
              ],
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _busy ? null : () => _run(toGallery: true),
                      icon: const Icon(Icons.download_rounded, size: 20),
                      label: const Text(AppStrings.cardSave),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _busy ? null : () => _run(toGallery: false),
                      icon: const Icon(Icons.send_rounded, size: 20),
                      label: const Text(AppStrings.cardSend),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _OptionChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Material(
      color: selected ? scheme.primary : scheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: selected ? scheme.onPrimary : scheme.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StyleOption extends StatelessWidget {
  final ShareCardStyle style;
  final bool selected;
  final VoidCallback onTap;

  const _StyleOption({
    required this.style,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final ShareCardPalette palette = style.palette;

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? scheme.primary : Colors.transparent,
            width: 2,
          ),
          color: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
        ),
        child: Column(
          children: <Widget>[
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: palette.gradient,
                ),
                border: Border.all(color: Colors.white24),
              ),
              child: selected
                  ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
                  : null,
            ),
            const SizedBox(height: 6),
            Text(
              style.label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: scheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
