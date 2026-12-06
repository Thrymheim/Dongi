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

/// یک نفر در صورتحساب مشترک
class SplitParticipant {
  const SplitParticipant({
    required this.id,
    required this.name,
    required this.share,
    this.paid = false,
    this.trackingNo,
    this.paidAt,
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

  SplitParticipant copyWith({
    bool? paid,
    DateTime? paidAt,
    bool clearPaidAt = false,
  }) =>
      SplitParticipant(
        id: id,
        name: name,
        share: share,
        paid: paid ?? this.paid,
        trackingNo: trackingNo,
        paidAt: clearPaidAt ? null : (paidAt ?? this.paidAt),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'share': share,
        'paid': paid,
        'tracking': trackingNo,
        'paidAt': paidAt?.toIso8601String(),
      };

  factory SplitParticipant.fromJson(Map<String, dynamic> json) =>
      SplitParticipant(
        id: json['id'] as String,
        name: json['name'] as String,
        share: (json['share'] as num?)?.toInt() ?? 0,
        paid: json['paid'] as bool? ?? false,
        trackingNo: (json['tracking'] as String?)?.trim().isEmpty ?? true
            ? null
            : (json['tracking'] as String?)?.trim(),
        paidAt: (json['paidAt'] as String?) == null
            ? null
            : DateTime.tryParse(json['paidAt'] as String),
      );
}

/// یک صورتحساب مشترک (دنگ)
class SplitBill {
  const SplitBill({
    required this.id,
    required this.title,
    required this.total,
    required this.date,
    required this.participants,
  });

  final String id;

  /// بابت چه چیزی؛ مثل «شام» یا «کافه»
  final String title;

  /// مبلغ کل به تومان
  final int total;

  /// تاریخ صورتحساب
  final DateTime date;

  final List<SplitParticipant> participants;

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

  SplitBill copyWith({List<SplitParticipant>? participants}) => SplitBill(
        id: id,
        title: title,
        total: total,
        date: date,
        participants: participants ?? this.participants,
      );

  /// تیک زدن یا برداشتن تیک پرداخت یک نفر
  SplitBill setPaid(String participantId, bool paid) => copyWith(
        participants: <SplitParticipant>[
          for (final SplitParticipant p in participants)
            p.id == participantId
                ? p.copyWith(
                    paid: paid,
                    paidAt: paid ? DateTime.now() : null,
                    clearPaidAt: !paid,
                  )
                : p,
        ],
      );

  /// ثبت یا پاک کردن شماره پیگیری بانکی یک نفر
  SplitBill setTracking(String participantId, String? trackingNo) =>
      copyWith(
        participants: <SplitParticipant>[
          for (final SplitParticipant p in participants)
            if (p.id == participantId)
              SplitParticipant(
                id: p.id,
                name: p.name,
                share: p.share,
                paid: p.paid,
                trackingNo: (trackingNo ?? '').trim().isEmpty
                    ? null
                    : trackingNo!.trim(),
                paidAt: p.paidAt,
              )
            else
              p,
        ],
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'total': total,
        'date': date.toIso8601String(),
        'participants':
            participants.map((SplitParticipant p) => p.toJson()).toList(),
      };

  factory SplitBill.fromJson(Map<String, dynamic> json) => SplitBill(
        id: json['id'] as String,
        title: json['title'] as String? ?? AppStrings.splitDefaultTitle,
        total: (json['total'] as num?)?.toInt() ?? 0,
        date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
        participants: <SplitParticipant>[
          for (final dynamic item
              in (json['participants'] as List<dynamic>? ?? const <dynamic>[]))
            SplitParticipant.fromJson(item as Map<String, dynamic>),
        ],
      );
}
