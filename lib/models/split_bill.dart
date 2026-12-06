// مدل «تقسیم دنگ» — یک صورتحساب مشترک با چک‌لیست پرداخت
import '../utils/strings.dart';

/// تقسیم مبلغ به سهم‌های مساوی
///
/// باقی‌مانده‌ی تقسیم (چند تومان) بین نفرات اول پخش می‌شود تا جمع سهم‌ها
/// دقیقاً برابر مبلغ کل بماند: ۱۰۰۰ بین ۳ نفر ← ۳۳۴، ۳۳۳، ۳۳۳
List<int> splitAmount(int total, int count) {
  if (count <= 0) return const <int>[];
  final int safeTotal = total < 0 ? 0 : total;
  final int base = safeTotal ~/ count;
  final int extra = safeTotal - base * count;
  return List<int>.generate(
    count,
    (int index) => base + (index < extra ? 1 : 0),
    growable: false,
  );
}

DateTime? _parseDate(Object? value) =>
    value is String ? DateTime.tryParse(value) : null;

/// یک نفر در صورتحساب مشترک
class SplitParticipant {
  const SplitParticipant({
    required this.id,
    required this.name,
    required this.share,
    this.paid = false,
    this.trackingNo,
    this.paidAt,
    this.updatedAt,
  });

  final String id;
  final String name;

  /// سهم این نفر به تومان
  final int share;

  /// آیا پرداخت کرده است
  final bool paid;

  /// شماره پیگیری بانکی که خودش وارد کرده
  final String? trackingNo;

  /// زمان تیک خوردن پرداخت
  final DateTime? paidAt;

  /// آخرین تغییر؛ برای ادغام کدهایی که از گوشی دیگران می‌آید
  final DateTime? updatedAt;

  /// نسخه‌ی این نفر با وضعیت پرداخت جدید
  SplitParticipant withPayment(bool paid) => SplitParticipant(
        id: id,
        name: name,
        share: share,
        paid: paid,
        trackingNo: trackingNo,
        paidAt: paid ? DateTime.now() : null,
        updatedAt: DateTime.now(),
      );

  /// نسخه‌ی این نفر با شماره پیگیری جدید (خالی یعنی پاک کردن)
  SplitParticipant withTracking(String? trackingNo) {
    final String trimmed = (trackingNo ?? '').trim();
    return SplitParticipant(
      id: id,
      name: name,
      share: share,
      paid: paid,
      trackingNo: trimmed.isEmpty ? null : trimmed,
      paidAt: paidAt,
      updatedAt: DateTime.now(),
    );
  }

  /// آیا این نسخه از نسخه‌ی دیگر تازه‌تر است؟
  ///
  /// اگر زمان تغییر نداشته باشند، تیک خورده بر تیک‌نخورده و شماره‌ی موجود بر
  /// شماره‌ی خالی اولویت دارد.
  bool isNewerThan(SplitParticipant other) {
    final DateTime mine =
        updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
    final DateTime theirs =
        other.updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
    if (mine != theirs) return mine.isAfter(theirs);
    if (paid != other.paid) return paid;
    return trackingNo != null && other.trackingNo == null;
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'share': share,
        'paid': paid,
        'tracking': trackingNo,
        'paidAt': paidAt?.toIso8601String(),
        'updatedAt': updatedAt?.toIso8601String(),
      };

  factory SplitParticipant.fromJson(Map<String, dynamic> json) {
    final String? tracking = (json['tracking'] as String?)?.trim();
    return SplitParticipant(
      id: json['id'] as String,
      name: json['name'] as String,
      share: (json['share'] as num?)?.toInt() ?? 0,
      paid: json['paid'] as bool? ?? false,
      trackingNo: (tracking == null || tracking.isEmpty) ? null : tracking,
      paidAt: _parseDate(json['paidAt']),
      updatedAt: _parseDate(json['updatedAt']),
    );
  }
}

/// یک صورتحساب مشترک (دنگ)
class SplitBill {
  const SplitBill({
    required this.id,
    required this.title,
    required this.total,
    required this.date,
    required this.participants,
    this.syncToken,
  });

  final String id;

  /// بابت چه چیزی؛ مثل «شام» یا «کافه»
  final String title;

  /// مبلغ کل به تومان
  final int total;

  /// تاریخ صورتحساب
  final DateTime date;

  final List<SplitParticipant> participants;

  /// کد لینک اشتراکی؛ null یعنی هنوز لینک ساخته نشده
  final String? syncToken;

  factory SplitBill.create({
    required String title,
    required int total,
    required List<String> names,
    DateTime? date,
  }) {
    final int stamp = DateTime.now().microsecondsSinceEpoch;
    final List<int> shares = splitAmount(total, names.length);
    final String cleanTitle = title.trim();

    return SplitBill(
      id: 'bill_$stamp',
      title: cleanTitle.isEmpty ? AppStrings.splitDefaultTitle : cleanTitle,
      total: total,
      date: date ?? DateTime.now(),
      participants: <SplitParticipant>[
        for (var i = 0; i < names.length; i++)
          SplitParticipant(
            id: 'part_${stamp}_$i',
            name: names[i].trim(),
            share: shares[i],
          ),
      ],
    );
  }

  int get peopleCount => participants.length;

  int get paidCount =>
      participants.where((SplitParticipant p) => p.paid).length;

  bool get allPaid => participants.isNotEmpty && paidCount == peopleCount;

  /// جمع مبالغی که پرداخت شده
  int get collectedAmount => participants
      .where((SplitParticipant p) => p.paid)
      .fold<int>(0, (int sum, SplitParticipant p) => sum + p.share);

  /// مبلغی که هنوز پرداخت نشده
  int get remainingAmount => total - collectedAmount;

  int get minShare => participants.isEmpty
      ? 0
      : participants
          .map((SplitParticipant p) => p.share)
          .reduce((int a, int b) => a < b ? a : b);

  int get maxShare => participants.isEmpty
      ? 0
      : participants
          .map((SplitParticipant p) => p.share)
          .reduce((int a, int b) => a > b ? a : b);

  /// وقتی باقی‌مانده‌ی تقسیم باعث می‌شود سهم‌ها یک تومان فرق کنند
  bool get evenShares => minShare == maxShare;

  SplitBill copyWith({
    List<SplitParticipant>? participants,
    String? syncToken,
  }) =>
      SplitBill(
        id: id,
        title: title,
        total: total,
        date: date,
        participants: participants ?? this.participants,
        syncToken: syncToken ?? this.syncToken,
      );

  /// تیک زدن یا برداشتن تیک پرداخت یک نفر
  SplitBill setPaid(String participantId, bool paid) => copyWith(
        participants: <SplitParticipant>[
          for (final SplitParticipant p in participants)
            p.id == participantId ? p.withPayment(paid) : p,
        ],
      );

  /// ثبت یا پاک کردن شماره پیگیری بانکی یک نفر
  SplitBill setTracking(String participantId, String? trackingNo) =>
      copyWith(
        participants: <SplitParticipant>[
          for (final SplitParticipant p in participants)
            p.id == participantId ? p.withTracking(trackingNo) : p,
        ],
      );

  /// ادغام وضعیتی که از گوشی دیگران آمده با نسخه‌ی خودمان
  ///
  /// عنوان، مبلغ و تاریخ همین نسخه می‌ماند و برای هر نفر تازه‌ترین تغییر
  /// (بر اساس زمان ویرایش) انتخاب می‌شود.
  SplitBill mergeWith(SplitBill incoming) {
    final Map<String, SplitParticipant> theirs = <String, SplitParticipant>{
      for (final SplitParticipant p in incoming.participants) p.id: p,
    };

    return copyWith(
      participants: <SplitParticipant>[
        for (final SplitParticipant p in participants)
          if (theirs[p.id] == null)
            p
          else if (theirs[p.id]!.isNewerThan(p))
            theirs[p.id]!
          else
            p,
      ],
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'total': total,
        'date': date.toIso8601String(),
        'participants':
            participants.map((SplitParticipant p) => p.toJson()).toList(),
        'syncToken': syncToken,
      };

  factory SplitBill.fromJson(Map<String, dynamic> json) => SplitBill(
        id: json['id'] as String,
        title: json['title'] as String? ?? AppStrings.splitDefaultTitle,
        total: (json['total'] as num?)?.toInt() ?? 0,
        date: _parseDate(json['date']) ?? DateTime.now(),
        participants: <SplitParticipant>[
          for (final dynamic item
              in (json['participants'] as List<dynamic>? ?? const <dynamic>[]))
            SplitParticipant.fromJson(item as Map<String, dynamic>),
        ],
        syncToken: json['syncToken'] as String?,
      );
}
