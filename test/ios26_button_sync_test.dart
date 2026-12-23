import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('native button follows effective enabled state', (tester) async {
    PlatformInfo.debugIOS26OrHigher = true;
    addTearDown(() => PlatformInfo.debugIOS26OrHigher = null);
    final updates = <bool>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('adaptive_platform_ui/ios26_button_0'),
      (call) async {
        if (call.method == 'setEnabled') {
          updates.add(call.arguments['enabled'] as bool);
        }
        return null;
      },
    );
    Future<void> show(VoidCallback? callback, {bool enabled = true}) =>
        tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: AdaptiveButton(
                label: 'Save',
                onPressed: callback,
                enabled: enabled,
              ),
            ),
          ),
        );
    var presses = 0;
    Future<void> press() async {
      await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        'adaptive_platform_ui/ios26_button_0',
        const StandardMethodCodec().encodeMethodCall(
          const MethodCall('pressed'),
        ),
        (_) {},
      );
    }

    await show(null);
    await press();
    await show(() => presses++);
    await press();
    expect(presses, 1);
    expect(updates, [true]);
    await show(() {});
    await show(null);
    expect(updates, [true, false]);
    await show(null, enabled: false);
    await show(() {}, enabled: false);
    expect(updates, [true, false]);
    await show(() {});
    await show(() => presses++, enabled: false);
    await press();
    expect(presses, 1);
    expect(updates, [true, false, true, false]);
  });
}
