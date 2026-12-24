import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUp(() => PlatformInfo.debugIsIOSOverride = true);
  tearDown(() => PlatformInfo.debugIsIOSOverride = null);

  Widget app(Widget child) => MaterialApp(
    home: Scaffold(body: Center(child: child)),
  );

  for (final radio in [false, true]) {
    final name = radio ? 'radio' : 'checkbox';
    Widget control(VoidCallback? tap) => radio
        ? AdaptiveRadio<int>(
            value: 1,
            groupValue: 1,
            toggleable: true,
            onChanged: tap == null
                ? null
                : (v) {
                    expect(v, isNull);
                    tap();
                  },
          )
        : AdaptiveCheckbox(
            value: true,
            onChanged: tap == null
                ? null
                : (v) {
                    expect(v, isFalse);
                    tap();
                  },
          );

    testWidgets('iOS $name exposes state and accepts taps outside its glyph', (
      t,
    ) async {
      var taps = 0;
      final w = control(() => taps++);
      await t.pumpWidget(app(w));
      final finder = find.byWidget(w);
      expect(
        t.getSemantics(finder),
        isSemantics(
          hasCheckedState: true,
          isChecked: true,
          hasEnabledState: true,
          isEnabled: true,
          isInMutuallyExclusiveGroup: radio,
          hasTapAction: true,
        ),
      );
      expect(t.getSize(finder), const Size.square(44));
      await t.tapAt(t.getTopLeft(finder) + const Offset(3, 3));
      expect(taps, 1);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      await t.sendKeyEvent(LogicalKeyboardKey.space);
      expect(taps, 2);
    });

    testWidgets('disabled iOS $name respects a compact parent', (t) async {
      final w = control(null);
      await t.pumpWidget(app(SizedBox.square(dimension: 28, child: w)));
      expect(t.getSize(find.byWidget(w)), const Size.square(28));
      expect(
        t.getSemantics(find.byWidget(w)),
        isSemantics(
          hasEnabledState: true,
          isEnabled: false,
          isChecked: true,
          hasTapAction: false,
        ),
      );
    });
  }

  testWidgets('mixed checkbox exposes its state and cycles to false', (
    t,
  ) async {
    bool? next;
    final w = AdaptiveCheckbox(
      value: null,
      tristate: true,
      onChanged: (v) => next = v,
    );
    await t.pumpWidget(app(w));
    expect(
      t.getSemantics(find.byWidget(w)),
      isSemantics(isCheckStateMixed: true),
    );
    await t.tap(find.byWidget(w));
    expect(next, isFalse);
  });

  testWidgets('unchecked controls announce false and activate once', (t) async {
    bool? checked;
    int? selected;
    final box = AdaptiveCheckbox(value: false, onChanged: (v) => checked = v);
    final radio = AdaptiveRadio<int>(
      value: 2,
      groupValue: 1,
      onChanged: (v) => selected = v,
    );
    await t.pumpWidget(app(Row(children: [box, radio])));
    for (final control in [box, radio]) {
      final finder = find.byWidget(control);
      expect(
        t.getSemantics(finder),
        isSemantics(hasCheckedState: true, isChecked: false),
      );
      await t.tap(finder);
    }
    expect(checked, true);
    expect(selected, 2);
  });
}
