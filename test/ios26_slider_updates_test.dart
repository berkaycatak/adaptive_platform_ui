import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('iOS 26 slider synchronizes updates and restores native colors', (
    t,
  ) async {
    PlatformInfo.debugIOS26OrHigher = true;
    addTearDown(() => PlatformInfo.debugIOS26OrHigher = null);
    final calls = <MethodCall>[];
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('adaptive_platform_ui/ios26_slider_0'),
      (call) async {
        if (call.method != 'setBrightness') calls.add(call);
        return null;
      },
    );
    Future<void> show({
      double min = 0,
      double max = 1,
      double value = 0.5,
      Color? track,
      Color? thumb,
    }) => t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: AdaptiveSlider(
              min: min,
              max: max,
              value: value,
              onChanged: (_) {},
              activeColor: track,
              thumbColor: thumb,
            ),
          ),
        ),
      ),
    );
    await show();
    await show(min: 10, max: 100, value: 50);
    expect(calls.map((c) => c.method), ['setRange', 'setValue']);
    expect(calls.first.arguments, {'min': 10.0, 'max': 100.0});
    expect(calls.last.arguments['value'], 50);
    calls.clear();
    await show(min: -10, max: -1, value: -2);
    expect(calls.map((c) => c.method), ['setRange', 'setValue']);
    calls.clear();
    await show();
    calls.clear();
    await show(value: 0.75);
    expect(calls.single.method, 'setValue');
    await show();
    calls.clear();
    await show(track: Colors.red, thumb: Colors.blue);
    expect(calls.map((c) => c.method), ['setActiveColor', 'setThumbColor']);
    expect(calls.first.arguments['color'], Colors.red.toARGB32());
    expect(calls.last.arguments['color'], Colors.blue.toARGB32());
    calls.clear();
    await show(thumb: Colors.blue);
    expect(calls.single.method, 'setActiveColor');
    expect(calls.single.arguments, {'color': null});
    calls.clear();
    await show();
    expect(calls.single.method, 'setThumbColor');
    expect(calls.single.arguments, {'color': null});
    calls.clear();
    await show();
    expect(calls, isEmpty);
  });
}
