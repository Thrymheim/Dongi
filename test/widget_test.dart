// تست ساده‌ی ویجت برای چیپ نفرات
import 'package:dongi/theme/app_theme.dart';
import 'package:dongi/widgets/player_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('چیپ اسم نفر نمایش داده می‌شود و حذف می‌شود', (
    WidgetTester tester,
  ) async {
    var deleted = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: Center(
            child: CurrentPlayerChip(
              index: 0,
              name: 'علی',
              onDelete: () => deleted = true,
            ),
          ),
        ),
      ),
    );

    expect(find.text('علی'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pump();

    expect(deleted, isTrue);
  });
}
