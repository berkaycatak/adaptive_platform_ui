import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _channel = MethodChannel('adaptive_platform_ui/native_root_tab_bar');

const _destinations = [
  AdaptiveNavigationDestination(icon: 'house', label: 'Home'),
  AdaptiveNavigationDestination(icon: 'bell', label: 'Alerts', badgeCount: 120),
];

void main() {
  late List<MethodCall> calls;

  setUp(() {
    PlatformInfo.debugIsIOSOverride = true;
    PlatformInfo.debugIOSVersionOverride = 27;
    calls = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, (call) async {
          calls.add(call);
          return null;
        });
  });

  tearDown(() {
    PlatformInfo.debugIsIOSOverride = null;
    PlatformInfo.debugIOSVersionOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null);
  });

  List<MethodCall> callsNamed(String method) =>
      calls.where((call) => call.method == method).toList();

  Future<void> sendFromNative(
    WidgetTester tester,
    String method,
    Object arguments,
  ) async {
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      _channel.name,
      _channel.codec.encodeMethodCall(MethodCall(method, arguments)),
      (_) {},
    );
    await tester.pump();
  }

  Widget app({
    List<AdaptiveNavigationDestination> destinations = _destinations,
    int selectedIndex = 0,
    ValueChanged<int>? onTap,
    NativeTabAction? action,
    Color? selectedItemColor,
    Color? unselectedItemColor,
    Brightness brightness = Brightness.light,
  }) {
    return MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(platformBrightness: brightness),
        child: CupertinoTheme(
          data: const CupertinoThemeData(
            primaryColor: CupertinoColors.systemPink,
          ),
          child: Scaffold(
            body: NativeRootTabBar(
              destinations: destinations,
              selectedIndex: selectedIndex,
              onTap: onTap ?? (_) {},
              action: action,
              selectedItemColor: selectedItemColor,
              unselectedItemColor: unselectedItemColor,
            ),
          ),
        ),
      ),
    );
  }

  Map setTabsArguments() => callsNamed('setTabs').last.arguments as Map;

  testWidgets('sends the tabs once, with the badge and the action', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        selectedIndex: 1,
        action: NativeTabAction(
          sfSymbol: 'plus',
          label: 'Create',
          onPressed: () {},
        ),
      ),
    );

    final setTabs = callsNamed('setTabs').single.arguments as Map;
    expect(setTabs['selectedIndex'], 1);
    final items = (setTabs['items'] as List).cast<Map>();
    expect(items.map((item) => item['id']), ['0', '1']);
    expect(items.map((item) => item['title']), ['Home', 'Alerts']);
    expect(items.map((item) => item['sfSymbol']), ['house', 'bell']);
    expect(items.map((item) => item['badge']), [null, '99+']);
    expect(setTabs['action'], {
      'id': 'action',
      'sfSymbol': 'plus',
      'title': 'Create',
    });
    expect(callsNamed('setHidden').single.arguments, {'hidden': false});
  });

  testWidgets('a rebuild with the same tabs sends nothing', (tester) async {
    await tester.pumpWidget(app());
    calls.clear();

    await tester.pumpWidget(app());

    expect(calls, isEmpty);
  });

  testWidgets('a new selected tab sends only the index', (tester) async {
    await tester.pumpWidget(app());
    calls.clear();

    await tester.pumpWidget(app(selectedIndex: 1));

    expect(calls.single.method, 'setSelectedIndex');
    expect(calls.single.arguments, {'index': 1});
  });

  testWidgets('a changed badge sends the tabs again', (tester) async {
    await tester.pumpWidget(app());
    calls.clear();

    await tester.pumpWidget(
      app(
        destinations: const [
          AdaptiveNavigationDestination(icon: 'house', label: 'Home'),
          AdaptiveNavigationDestination(
            icon: 'bell',
            label: 'Alerts',
            badgeCount: 3,
          ),
        ],
      ),
    );

    final items =
        (callsNamed('setTabs').single.arguments as Map)['items'] as List;
    expect((items[1] as Map)['badge'], '3');
    expect(callsNamed('setSelectedIndex'), isEmpty);
  });

  testWidgets('hides the bar while a page is pushed and shows it after pop', (
    tester,
  ) async {
    await tester.pumpWidget(app());
    calls.clear();

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.push(
      MaterialPageRoute<void>(builder: (_) => const Text('Detail')),
    );
    await tester.pumpAndSettle();
    expect(callsNamed('setHidden').single.arguments, {'hidden': true});

    calls.clear();
    navigator.pop();
    await tester.pumpAndSettle();
    expect(callsNamed('setHidden').single.arguments, {'hidden': false});
  });

  testWidgets('hides the bar while a dialog is open', (tester) async {
    await tester.pumpWidget(app());
    calls.clear();

    showDialog<void>(
      context: tester.element(find.byType(Scaffold)),
      builder: (_) => const Text('Dialog'),
    );
    await tester.pumpAndSettle();

    expect(callsNamed('setHidden').single.arguments, {'hidden': true});
  });

  testWidgets('a tapped tab calls onTap and is not sent back', (tester) async {
    final tapped = <int>[];
    await tester.pumpWidget(app(onTap: tapped.add));
    calls.clear();

    await sendFromNative(tester, 'onTabSelected', {'index': 1});
    await tester.pumpWidget(app(selectedIndex: 1, onTap: tapped.add));

    expect(tapped, [1]);
    expect(calls, isEmpty);
  });

  testWidgets('the action runs its own callback, not onTap', (tester) async {
    final tapped = <int>[];
    var actionCount = 0;
    await tester.pumpWidget(
      app(
        onTap: tapped.add,
        action: NativeTabAction(
          sfSymbol: 'plus',
          label: 'Create',
          onPressed: () => actionCount++,
        ),
      ),
    );

    await sendFromNative(tester, 'onAction', {'id': 'action'});

    expect(actionCount, 1);
    expect(tapped, isEmpty);
  });

  testWidgets('going away hides the bar', (tester) async {
    await tester.pumpWidget(app());
    calls.clear();

    await tester.pumpWidget(const MaterialApp(home: SizedBox()));

    expect(callsNamed('setHidden').single.arguments, {'hidden': true});
  });

  testWidgets('sends the badge colours, like the existing tab bar', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        destinations: const [
          AdaptiveNavigationDestination(icon: 'house', label: 'Home'),
          AdaptiveNavigationDestination(
            icon: 'person',
            label: 'Profile',
            badgeText: 'New',
            badgeColor: Color(0xFF34C759),
            badgeTextColor: Color(0xFFFFFFFF),
          ),
        ],
      ),
    );

    final items = (setTabsArguments()['items'] as List).cast<Map>();
    expect(items.map((item) => item['badge']), [null, 'New']);
    expect(items.map((item) => item['badgeColor']), [null, 0xFF34C759]);
    expect(items.map((item) => item['badgeTextColor']), [null, 0xFFFFFFFF]);
  });

  testWidgets('a changed badge colour sends the tabs again', (tester) async {
    Widget withBadgeColor(Color color) => app(
      destinations: [
        AdaptiveNavigationDestination(
          icon: 'bell',
          label: 'Alerts',
          badgeCount: 1,
          badgeColor: color,
        ),
      ],
    );
    await tester.pumpWidget(withBadgeColor(const Color(0xFF34C759)));
    calls.clear();

    await tester.pumpWidget(withBadgeColor(const Color(0xFF007AFF)));

    final items = (setTabsArguments()['items'] as List).cast<Map>();
    expect(items.single['badgeColor'], 0xFF007AFF);
  });

  testWidgets('the selected tab takes the theme colour by default', (
    tester,
  ) async {
    await tester.pumpWidget(app());

    expect(
      setTabsArguments()['tint'],
      CupertinoColors.systemPink.color.toARGB32(),
    );
    expect(setTabsArguments()['unselectedItemTint'], isNull);
  });

  testWidgets('dark mode sends the dark theme colour', (tester) async {
    await tester.pumpWidget(app());
    calls.clear();

    await tester.pumpWidget(app(brightness: Brightness.dark));

    expect(
      setTabsArguments()['tint'],
      CupertinoColors.systemPink.darkColor.toARGB32(),
    );
  });

  testWidgets('custom colours win over the theme and update', (tester) async {
    await tester.pumpWidget(
      app(
        selectedItemColor: const Color(0xFFFF9500),
        unselectedItemColor: const Color(0xFF8E8E93),
      ),
    );
    expect(setTabsArguments()['tint'], 0xFFFF9500);
    expect(setTabsArguments()['unselectedItemTint'], 0xFF8E8E93);
    calls.clear();

    await tester.pumpWidget(app());

    expect(
      setTabsArguments()['tint'],
      CupertinoColors.systemPink.color.toARGB32(),
    );
    expect(setTabsArguments()['unselectedItemTint'], isNull);
  });

  for (final (name, isIOS, version) in [
    ('Android', false, 0),
    ('iOS 26', true, 26),
    ('iOS 18', true, 18),
  ]) {
    testWidgets('does nothing on $name, where iOS does not hold the app', (
      tester,
    ) async {
      PlatformInfo.debugIsIOSOverride = isIOS;
      PlatformInfo.debugIOSVersionOverride = version;
      expect(NativeRootTabBar.isSupported, isFalse);

      await tester.pumpWidget(app());
      await tester.pumpWidget(app(selectedIndex: 1));
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));

      expect(calls, isEmpty);
    });
  }
}
