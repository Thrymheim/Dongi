// چیپ‌های اسم نفرات
import 'package:flutter/material.dart';

class CurrentPlayerChip extends StatelessWidget {
  final int index;
  final String name;
  final VoidCallback onDelete;

  const CurrentPlayerChip({
    super.key,
    required this.index,
    required this.name,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return InputChip(
      label: Text(name),
      onDeleted: onDelete,
      deleteIcon: const Icon(Icons.close_rounded, size: 18),
      deleteButtonTooltipMessage: 'حذف',
      backgroundColor: scheme.primaryContainer,
      labelStyle: TextStyle(
        fontFamily: 'Vazirmatn',
        fontWeight: FontWeight.w600,
        color: scheme.onPrimaryContainer,
      ),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
    );
  }
}

class SavedPlayerChip extends StatelessWidget {
  final String name;
  final bool disabled;
  final VoidCallback onAdd;

  const SavedPlayerChip({
    super.key,
    required this.name,
    required this.onAdd,
    this.disabled = false,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return ActionChip(
      label: Text(name),
      avatar: const Icon(Icons.add_rounded, size: 17),
      onPressed: disabled ? null : onAdd,
      tooltip: disabled ? 'به بازی اضافه شده' : 'افزودن به بازی',
      backgroundColor: scheme.surface,
      labelStyle: TextStyle(
        fontFamily: 'Vazirmatn',
        fontWeight: FontWeight.w500,
        color: disabled ? scheme.onSurface.withValues(alpha: 0.4) : scheme.onSurface,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: scheme.outlineVariant.withValues(alpha: 0.7),
        ),
      ),
    );
  }
}
