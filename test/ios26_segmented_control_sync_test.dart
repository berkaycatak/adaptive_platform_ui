import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('syncs native availability, items and selection on rebuild', (
    tester,
  ) async {
    PlatformInfo.debugIOS26OrHigher = true;
    addTearDown(() => PlatformInfo.debugIOS26OrHigher = null);
    final calls = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('adaptive_platform_ui/ios26_segmented_control_0'),
      (call) async {
        if (call.method != 'setBrightness') calls.add(call);
        return null;
      },
    );
    Future<void> show({
      bool enabled = true,
      int index = 0,
      double? size,
      Color? tint,
      List<String>? icons,
      List<String>? labels,
    }) => tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AdaptiveSegmentedControl(
            labels: labels ?? ['A', 'B', 'C'],
            sfSymbols: icons,
            iconSize: size,
            iconColor: tint,
            selectedIndex: index,
            enabled: enabled,
            onValueChanged: (_) {},
          ),
        ),
      ),
    );
    await show(enabled: false);
    await show();
    await show();
    expect(calls.map((c) => c.method), ['setEnabled']);
    expect(calls.single.arguments['enabled'], true);
    calls.clear();
    await show(index: 2);
    expect(calls.single.method, 'setSelectedIndex');
    calls.clear();
    await show(labels: ['X', 'Y'], index: 1);
    expect(calls.single.method, 'setSegments');
    expect(calls.single.arguments['labels'], ['X', 'Y']);
    expect(calls.single.arguments['selectedIndex'], 1);
    calls.clear();
    await show(icons: ['house', 'star', 'bell']);
    expect(calls.single.arguments['sfSymbols'], ['house', 'star', 'bell']);
    calls.clear();
    await show(icons: ['house', 'star', 'bell'], size: 21, tint: Colors.red);
    expect(calls.single.arguments['iconSize'], 21);
    expect(calls.single.arguments['iconColor'], Colors.red.toARGB32());
    calls.clear();
    await show(enabled: false);
    expect(
      calls.map((c) => c.method),
      containsAll(['setSegments', 'setEnabled']),
    );
    expect(
      calls.firstWhere((c) => c.method == 'setEnabled').arguments['enabled'],
      false,
    );
    expect(
      calls.firstWhere((c) => c.method == 'setSegments').arguments['sfSymbols'],
      isNull,
    );
  });
}
