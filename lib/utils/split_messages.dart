// متن آماده برای اشتراک‌گذاری یک دنگ مشترک
import '../models/split_bill.dart';
import 'format.dart';
import 'jalali.dart';
import 'strings.dart';

/// سهم هر نفر؛ اگر باقی‌مانده‌ی تقسیم سهم‌ها را یک تومان فرق انداخته باشد
/// بازه نمایش داده می‌شود.
String splitShareText(SplitBill bill) => bill.evenShares
    ? formatToman(bill.minShare)
    : '${formatNumber(bill.minShare)} تا ${formatToman(bill.maxShare)}';

/// پیام «سهم دنگت رو بده» برای فرستادن در گروه
String splitShareMessage(SplitBill bill) {
  final JalaliDate date = JalaliDate.fromDateTime(bill.date);
  final StringBuffer buffer = StringBuffer()
    ..writeln('🧾 ${bill.title} — ${date.longFormatted}')
    ..writeln('مبلغ کل: ${formatToman(bill.total)}')
    ..writeln(
      '${formatNumber(bill.peopleCount)} نفر — سهم هر نفر: ${splitShareText(bill)}',
    )
    ..writeln()
    ..writeln('وضعیت پرداخت:');

  for (final SplitParticipant participant in bill.participants) {
    buffer.writeln(
      '${participant.paid ? '✅' : '⬜'} ${participant.name} — '
      '${formatToman(participant.share)}',
    );
  }

  buffer
    ..writeln()
    ..write(
      bill.allPaid
          ? 'همه حساب کردن، دستتون درد نکنه 🎉'
          : 'سهم دنگت رو واریز کن و بعد توی دنگی تیک بزن 🙏',
    );

  return buffer.toString();
}

/// پیام ارسال لینک برای اعضای گروه
String splitLinkMessage(SplitBill bill, String link) =>
    '${splitShareMessage(bill)}\n\n'
    'این لینک رو باز کن، اسم خودت رو تیک بزن و اگر پرداخت کردی شماره پیگیری رو '
    'کنارش بذار:\n$link';

/// موضوع پیام اشتراک‌گذاری
String splitShareSubject(SplitBill bill) => '${AppStrings.splitShareSubject} — ${bill.title}';
