// سبک‌های رنگی کارت نتیجه و پالت هر کدام
import 'package:flutter/material.dart';

import '../utils/strings.dart';

enum ShareCardStyle { brand, midnight, sunset }

/// پالت رنگی یک کارت؛ مستقل از تم روشن/تاریک اپ است تا تصویر همیشه خوانا باشد
class ShareCardPalette {
  final List<Color> gradient;
  final Color text;
  final Color muted;
  final Color chip;
  final Color accent;

  const ShareCardPalette({
    required this.gradient,
    required this.text,
    required this.muted,
    required this.chip,
    required this.accent,
  });
}

extension ShareCardStyleInfo on ShareCardStyle {
  String get label {
    switch (this) {
      case ShareCardStyle.brand:
        return AppStrings.cardStyleBrand;
      case ShareCardStyle.midnight:
        return AppStrings.cardStyleMidnight;
      case ShareCardStyle.sunset:
        return AppStrings.cardStyleSunset;
    }
  }

  /// کلید ذخیره‌سازی در تنظیمات
  String get key {
    switch (this) {
      case ShareCardStyle.brand:
        return 'brand';
      case ShareCardStyle.midnight:
        return 'midnight';
      case ShareCardStyle.sunset:
        return 'sunset';
    }
  }

  ShareCardPalette get palette {
    switch (this) {
      case ShareCardStyle.brand:
        return const ShareCardPalette(
          gradient: <Color>[
            Color(0xFF8B6BFF),
            Color(0xFF6C4DF6),
            Color(0xFF3B1C9E),
          ],
          text: Colors.white,
          muted: Color(0xCCFFFFFF),
          chip: Color(0x2EFFFFFF),
          accent: Color(0xFFFFC94D),
        );
      case ShareCardStyle.midnight:
        return const ShareCardPalette(
          gradient: <Color>[
            Color(0xFF2E2A5A),
            Color(0xFF17142E),
            Color(0xFF08070F),
          ],
          text: Colors.white,
          muted: Color(0xB3FFFFFF),
          chip: Color(0x1FFFFFFF),
          accent: Color(0xFFB9A6FF),
        );
      case ShareCardStyle.sunset:
        return const ShareCardPalette(
          gradient: <Color>[
            Color(0xFFF4663C),
            Color(0xFFD81B60),
            Color(0xFF4A148C),
          ],
          text: Colors.white,
          muted: Color(0xCCFFFFFF),
          chip: Color(0x33FFFFFF),
          accent: Color(0xFFFFE082),
        );
    }
  }
}

ShareCardStyle shareCardStyleFromKey(String? key) {
  switch (key) {
    case 'midnight':
      return ShareCardStyle.midnight;
    case 'sunset':
      return ShareCardStyle.sunset;
    default:
      return ShareCardStyle.brand;
  }
}
