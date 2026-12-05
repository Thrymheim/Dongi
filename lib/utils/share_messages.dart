// جمله‌های آماده‌ی کارت نتیجه — هر بار یکی به‌صورت تصادفی انتخاب می‌شود
import 'dart:math' as math;

import '../models/game_record.dart';
import 'strings.dart';

/// موضوع حساب بدون پیشوند «دنگ» تا داخل جمله روان باشد
///
/// مثلاً ورودی «دنگ شام» یا «شام» هر دو به «شام» تبدیل می‌شوند.
String? shareSubjectOf(GameRecord record) {
  final String text = (record.title ?? '').trim();
  if (text.isEmpty) return null;
  if (text.startsWith(AppStrings.potPrefix)) {
    final String stripped = text.substring(AppStrings.potPrefix.length).trim();
    return stripped.isEmpty ? null : stripped;
  }
  return text;
}

typedef ShareMessageBuilder = String Function(String loser, String? subject);

String _opening(String loser, String? subject) => subject == null
    ? 'امشب حساب با $loser است! 💸'
    : 'امشب حساب $subject با $loser است! 💸';

String _wallet(String loser, String? subject) => subject == null
    ? '$loser جان، کیف پولت رو آماده کن!'
    : '$loser جان، کیف پولت رو برای $subject آماده کن!';

String _lottery(String loser, String? subject) => subject == null
    ? 'قرعه به نام $loser افتاد 😅'
    : 'قرعه‌ی $subject به نام $loser افتاد 😅';

String _noHaggle(String loser, String? subject) => subject == null
    ? 'تعارف نکن $loser، نوبت توئه پول رو بدی!'
    : 'تعارف نکن $loser، نوبت توئه پول $subject رو بدی!';

/// همه‌ی جمله‌های ممکن؛ برای افزودن جمله‌ی جدید فقط یک تابع اینجا اضافه کن
const List<ShareMessageBuilder> shareMessageBuilders = <ShareMessageBuilder>[
  _opening,
  _wallet,
  _lottery,
  _noHaggle,
];

/// یک جمله‌ی تصادفی برای بازنده‌ی این رکورد
String randomShareMessage(GameRecord record, {math.Random? random}) {
  final math.Random rng = random ?? math.Random();
  final ShareMessageBuilder builder =
      shareMessageBuilders[rng.nextInt(shareMessageBuilders.length)];
  return builder(record.loser, shareSubjectOf(record));
}
