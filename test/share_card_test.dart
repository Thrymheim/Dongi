// تست چیدمان کارت اشتراک‌گذاری و جمله‌های آماده
import 'package:dongi/models/game_record.dart';
import 'package:dongi/models/share_card_style.dart';
import 'package:dongi/utils/share_messages.dart';
import 'package:dongi/widgets/share_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

GameRecord _record({
  List<String>? players,
  String loser = 'علی',
  int? amount,
  String? title,
  GameMode mode = GameMode.wheel,
}) =>
    GameRecord(
      id: 'test',
      date: DateTime(2026, 12, 4),
      players: players ?? <String>['علی', 'مریم', 'رضا'],
      loser: loser,
      mode: mode,
      title: title,
      amount: amount,
    );

Future<void> _pump(WidgetTester tester, Widget card) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: Center(child: card)),
    ),
  );
  await tester.pump();
}

void main() {
  group('کارت نتیجه', () {
    testWidgets('۸ نفر با اسم‌های بلند در هر سه سبک و دو نسبت سرریز نمی‌کند',
        (WidgetTester tester) async {
      final GameRecord record = _record(
        players: <String>[
          'علی',
          'مریم',
          'محمدرضاکلاگر',
          'سیدمحمدحسین',
          'نگار',
          'امیرحسین',
          'زهرا',
          'بهنام',
        ],
        loser: 'سیدمحمدحسین',
        amount: 1250000,
        title: 'کرایه تاکسی',
      );

      for (final ShareCardStyle style in ShareCardStyle.values) {
        for (final bool story in <bool>[false, true]) {
          await _pump(
            tester,
            ShareCard(
              record: record,
              style: style,
              message: randomShareMessage(record),
              story: story,
            ),
          );
          expect(tester.takeException(), isNull);
        }
      }
    });

    testWidgets('اسم خیلی بلند کوچک می‌شود و بیرون نمی‌زند',
        (WidgetTester tester) async {
      final GameRecord record = _record(
        players: <String>['محمدرضانوروزی‌کلاگری', 'علی'],
        loser: 'محمدرضانوروزی‌کلاگری',
      );

      await _pump(
        tester,
        ShareCard(
          record: record,
          style: ShareCardStyle.brand,
          message: randomShareMessage(record),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('بازی دو نفره‌ی بدون مبلغ و حالت حذفی', (WidgetTester tester) async {
      final GameRecord record = _record(
        players: <String>['علی', 'مریم'],
        loser: 'مریم',
        mode: GameMode.elimination,
      );

      await _pump(
        tester,
        ShareCard(
          record: record,
          style: ShareCardStyle.sunset,
          message: randomShareMessage(record),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('مریم'), findsWidgets);
    });
  });

  group('جمله‌های کارت', () {
    test('چهار جمله تعریف شده و همه اسم بازنده را دارند', () {
      expect(shareMessageBuilders, hasLength(4));
      for (final ShareMessageBuilder builder in shareMessageBuilders) {
        expect(builder('علی', null), contains('علی'));
      }
    });

    test('موضوع حساب وارد جمله می‌شود و پیشوند «دنگ» حذف می‌شود', () {
      final GameRecord record = _record(title: 'دنگ شام');
      expect(shareSubjectOf(record), 'شام');

      for (final ShareMessageBuilder builder in shareMessageBuilders) {
        expect(builder('علی', 'شام'), contains('شام'));
      }
    });

    test('بدون موضوع، جمله‌ی ناقص نمی‌ماند', () {
      final GameRecord record = _record();
      expect(shareSubjectOf(record), isNull);
      for (final ShareMessageBuilder builder in shareMessageBuilders) {
        final String text = builder('علی', null);
        expect(text.trim(), isNotEmpty);
        expect(text, isNot(contains('  ')));
      }
    });
  });
}
