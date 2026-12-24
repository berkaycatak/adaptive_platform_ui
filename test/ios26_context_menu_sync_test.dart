import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('iOS 18 disables the Cupertino action', (tester) async {
    PlatformInfo.debugIsIOSOverride = true;
    PlatformInfo.debugIOSVersionOverride = 18;
    addTearDown(() {
      PlatformInfo.debugIsIOSOverride = null;
      PlatformInfo.debugIOSVersionOverride = null;
    });
    await tester.pumpWidget(
      CupertinoApp(
        home: Center(
          child: AdaptiveContextMenu(
            actions: [
              AdaptiveContextMenuAction(
                title: 'Delete',
                isDisabled: true,
                onPressed: () {},
              ),
            ],
            child: const Text('Item'),
          ),
        ),
      ),
    );
    final menu = tester.widget<CupertinoContextMenu>(
      find.byType(CupertinoContextMenu),
    );
    expect(
      (menu.actions.single as CupertinoContextMenuAction).onPressed,
      isNull,
    );
  });

  testWidgets('native selections respect disabled actions and view lifetime', (
    tester,
  ) async {
    final messenger = tester.binding.defaultBinaryMessenger;
    final ids = <int>[];
    messenger.setMockMethodCallHandler(SystemChannels.platform_views, (
      call,
    ) async {
      if (call.method == 'create') ids.add(call.arguments['id'] as int);
      return null;
    });
    final taps = <String>[];
    Future<void> show(
      String token, {
      bool disabled = false,
      String icon = 'star',
      bool destructive = false,
      List<String> titles = const ['A_B', 'C'],
    }) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: SizedBox(
              width: 120,
              height: 60,
              child: IOS26ContextMenu(
                actions: [
                  for (final title in titles)
                    AdaptiveContextMenuAction(
                      title: title,
                      icon: icon,
                      isDisabled: disabled,
                      isDestructive: destructive,
                      onPressed: () => taps.add(token),
                    ),
                ],
                child: const Text('Item'),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
    }

    Future<void> select(int id, int index) async {
      await messenger.handlePlatformMessage(
        'adaptive_platform_ui/ios26_context_menu_$id',
        const StandardMethodCodec().encodeMethodCall(
          MethodCall('itemSelected', {'index': index}),
        ),
        (reply) {
          if (reply != null) const StandardMethodCodec().decodeEnvelope(reply);
        },
      );
    }

    await show('first');
    await show('current');
    await select(ids.single, 0);
    expect(taps, ['current']);
    await show('disabled', disabled: true);
    await select(ids.last, 0);
    expect(taps, ['current']);
    expect(ids, hasLength(2));
    await show('updated', icon: 'heart');
    await select(ids.first, 0);
    await select(ids.last, -1);
    await select(ids.last, 2);
    expect(taps, ['current']);
    await select(ids.last, 1);
    expect(taps, ['current', 'updated']);
    await show('new icon');
    await show('destructive', destructive: true);
    await show('other titles', destructive: true, titles: ['A', 'B_C']);
    expect(ids, hasLength(6));
  });
}
