import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoDatePicker, CupertinoDatePickerMode;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUp(() => PlatformInfo.debugIsIOSOverride = true);
  tearDown(() => PlatformInfo.debugIsIOSOverride = null);
  DateTime at(int hour, int minute, [int second = 0]) =>
      DateTime(2026, 12, 23, hour, minute, second);
  for (final (name, initial, first, last, expected) in [
    (
      'upper bound before midnight',
      at(23, 58),
      at(0, 0),
      at(23, 59),
      at(23, 45),
    ),
    ('lower bound with seconds', at(9, 2), at(9, 0, 1), at(10, 0), at(9, 15)),
    ('inclusive upper bound', at(9, 14), at(9, 0), at(9, 15), at(9, 15)),
    ('ordinary rounding', at(9, 37), at(9, 0), at(10, 0), at(9, 30)),
  ]) {
    testWidgets('iOS minute interval respects $name', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: Text('Open'))),
      );
      final result = AdaptiveDatePicker.show(
        context: tester.element(find.text('Open')),
        initialDate: initial,
        firstDate: first,
        lastDate: last,
        mode: CupertinoDatePickerMode.dateAndTime,
        minuteInterval: 15,
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<CupertinoDatePicker>(find.byType(CupertinoDatePicker))
            .initialDateTime,
        expected,
      );
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(await result, expected);
    });
  }
  testWidgets('rejects an interval with no selectable time before opening', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: Text('Open'))),
    );
    final result = AdaptiveDatePicker.show(
      context: tester.element(find.text('Open')),
      initialDate: at(9, 5),
      firstDate: at(9, 2),
      lastDate: at(9, 8),
      mode: CupertinoDatePickerMode.dateAndTime,
      minuteInterval: 15,
    );
    Object? error;
    result.then<void>(
      (_) {},
      onError: (Object e) {
        error = e;
      },
    );
    await tester.pumpAndSettle();
    expect(find.byType(CupertinoDatePicker), findsNothing);
    expect(error, isArgumentError);
  });
}
