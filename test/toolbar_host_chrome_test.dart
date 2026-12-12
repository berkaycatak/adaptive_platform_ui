import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:adaptive_platform_ui/src/platform/system_vertical_bar.dart';
import 'package:adaptive_platform_ui/src/toolbar/duo_vertical_bar.dart';
import 'package:adaptive_platform_ui/src/toolbar/hosted_duo_bar.dart';
import 'package:adaptive_platform_ui/src/toolbar/hosted_top_toolbar.dart';
import 'package:adaptive_platform_ui/src/toolbar/toolbar_blend.dart';
import 'package:adaptive_platform_ui/src/toolbar/toolbar_chrome_scope.dart';
import 'package:adaptive_platform_ui/src/widgets/ios26/ios26_scaffold.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoIcons, CupertinoPageRoute;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foldable/foldable.dart';

/// Geometry measured on the iPhone Duo inner display (iOS 27.1 simulator).
const Size duoLandscape = Size(951, 669);

/// Split View on the inner display, measured on the iOS 27.1 simulator.
const Size duoSplitPane = Size(469, 669);

FoldableData duoInnerDisplay() => FoldableData(
  capabilities: FoldableData.unsupported.capabilities,
  status: FoldableData.unsupported.status,
  angleDegrees: FoldableData.unsupported.angleDegrees,
  regions: const [
    ReservedRegion(
      kind: ReservedRegionKind.occlusion,
      bounds: Rect.fromLTRB(867, 0, 951, 120),
      isActive: true,
    ),
  ],
  displayFeatures: const [],
  horizontalSizeClass: SizeClass.regular,
  verticalSizeClass: SizeClass.regular,
);

Widget page(
  String title, {
  IconData? action,
  VoidCallback? onAction,
  bool tabs = false,
  Widget? body,
}) => AdaptiveScaffold(
  appBar: AdaptiveAppBar(
    title: title,
    useNativeToolbar: true,
    actions: [
      if (action != null)
        AdaptiveAppBarAction(icon: action, onPressed: onAction ?? () {}),
    ],
  ),
  bottomNavigationBar: tabs
      ? AdaptiveBottomNavigationBar(
          selectedIndex: 0,
          onTap: (_) {},
          items: const [
            AdaptiveNavigationDestination(icon: Icons.home, label: 'Home'),
            AdaptiveNavigationDestination(icon: Icons.info, label: 'Info'),
          ],
        )
      : null,
  body: body ?? Center(child: Text('body:$title')),
);

Widget hostedApp({
  required Widget home,
  GlobalKey<NavigatorState>? navigatorKey,
  SystemVerticalBarEdge? edge,
}) => MaterialApp(
  navigatorKey: navigatorKey,
  builder: (context, child) => AdaptiveToolbarHost(
    debugFold: duoInnerDisplay(),
    debugVerticalBarEdge: edge,
    child: child!,
  ),
  home: home,
);

void useDuoLandscape(WidgetTester tester) {
  tester.view.physicalSize = duoLandscape;
  tester.view.devicePixelRatio = 1;
  tester.view.padding = const FakeViewPadding(right: 84, bottom: 34);
  tester.view.viewPadding = const FakeViewPadding(right: 84, bottom: 34);
  addTearDown(tester.view.reset);
}

/// A Split View pane of the inner display with the insets measured there.
void useDuoPane(WidgetTester tester, FakeViewPadding padding) {
  tester.view.physicalSize = duoSplitPane;
  tester.view.devicePixelRatio = 1;
  tester.view.padding = padding;
  tester.view.viewPadding = padding;
  addTearDown(tester.view.reset);
}

/// Insets of the leading pane (no side inset) and of the trailing pane.
const FakeViewPadding duoLeftPane = FakeViewPadding(bottom: 34);
const FakeViewPadding duoRightPane = FakeViewPadding(right: 84, bottom: 34);

/// Counts taps in its own State, to tell a rebuilt route from a kept one.
class _Counter extends StatefulWidget {
  const _Counter();

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  int count = 0;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topLeft,
    child: GestureDetector(
      onTap: () => setState(() => count++),
      child: Text('count:$count'),
    ),
  );
}

/// The fixed chrome. It layers one [DuoVerticalBar] per page involved in a
/// transition, so position is asserted on the chrome and content inside it.
Finder get bar => find.byType(HostedDuoBar);
Finder inBar(Finder finder) => find.descendant(of: bar, matching: finder);

/// Opacity of the page layer (or shared back layer) [finder] is drawn in.
double opacityOf(WidgetTester tester, Finder finder) => tester
    .widget<FadeTransition>(
      find.ancestor(
        of: inBar(finder),
        // Layers are keyed; the buttons' own press feedback fades are not.
        matching: find.byWidgetPredicate(
          (w) => w is FadeTransition && w.key != null,
        ),
      ),
    )
    .opacity
    .value;

void main() {
  testWidgets('one fixed bar shows the controls of the page in front', (
    tester,
  ) async {
    useDuoLandscape(tester);
    final nav = GlobalKey<NavigatorState>();
    var added = 0;
    await tester.pumpWidget(
      hostedApp(
        navigatorKey: nav,
        home: page('Home', action: Icons.add, onAction: () => added++),
      ),
    );
    await tester.pump();

    expect(bar, findsOneWidget);
    expect(inBar(find.byIcon(Icons.add)), findsOneWidget);
    final barRect = tester.getRect(bar);
    expect(barRect.right, duoLandscape.width);

    await tester.tap(inBar(find.byIcon(Icons.add)));
    expect(added, 1);

    nav.currentState!.push(
      MaterialPageRoute<void>(
        builder: (_) => page('Detail', action: Icons.share),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // Mid-transition the chrome has not moved, and it is handing over from
    // the outgoing page's controls to the incoming page's.
    expect(bar, findsOneWidget);
    expect(tester.getRect(bar), barRect);
    expect(opacityOf(tester, find.byIcon(Icons.add)), lessThan(1));
    expect(opacityOf(tester, find.byIcon(Icons.share)), lessThan(1));

    await tester.pumpAndSettle();
    expect(tester.getRect(bar), barRect);
    expect(inBar(find.byIcon(Icons.add)), findsNothing);
    expect(opacityOf(tester, find.byIcon(Icons.share)), 1);
  });

  testWidgets('back appears for a pushed page and pops it', (tester) async {
    useDuoLandscape(tester);
    final nav = GlobalKey<NavigatorState>();
    await tester.pumpWidget(hostedApp(navigatorKey: nav, home: page('Home')));
    await tester.pump();
    expect(inBar(find.byType(DuoBarBackButton)), findsNothing);

    nav.currentState!.push(
      MaterialPageRoute<void>(builder: (_) => page('Detail')),
    );
    await tester.pumpAndSettle();
    expect(inBar(find.byType(DuoBarBackButton)), findsOneWidget);

    await tester.tap(inBar(find.byType(DuoBarBackButton)));
    await tester.pumpAndSettle();

    expect(find.text('body:Detail'), findsNothing);
    expect(find.text('body:Home'), findsOneWidget);
    expect(inBar(find.byType(DuoBarBackButton)), findsNothing);
  });

  testWidgets('back pops the nested navigator that owns the page', (
    tester,
  ) async {
    useDuoLandscape(tester);
    final tabNav = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      hostedApp(
        home: AdaptiveScaffold(
          body: Navigator(
            key: tabNav,
            onGenerateRoute: (_) =>
                MaterialPageRoute<void>(builder: (_) => page('Tab root')),
          ),
        ),
      ),
    );
    await tester.pump();

    tabNav.currentState!.push(
      MaterialPageRoute<void>(builder: (_) => page('Tab detail')),
    );
    await tester.pumpAndSettle();

    await tester.tap(inBar(find.byType(DuoBarBackButton)));
    await tester.pumpAndSettle();
    expect(find.text('body:Tab root'), findsOneWidget);
    expect(find.text('body:Tab detail'), findsNothing);
  });

  double chromeOpacity(WidgetTester tester) => tester
      .widget<FadeTransition>(
        find.descendant(of: bar, matching: find.byType(FadeTransition)).first,
      )
      .opacity
      .value;

  testWidgets('a dialog on top dims the bar and makes it inert', (
    tester,
  ) async {
    useDuoLandscape(tester);
    final nav = GlobalKey<NavigatorState>();
    var added = 0;
    await tester.pumpWidget(
      hostedApp(
        navigatorKey: nav,
        home: page('Home', action: Icons.add, onAction: () => added++),
      ),
    );
    await tester.pump();
    expect(chromeOpacity(tester), 1);

    showDialog<void>(
      context: nav.currentContext!,
      barrierDismissible: false,
      builder: (_) => const AlertDialog(title: Text('Sure?')),
    );
    await tester.pumpAndSettle();

    // Like a navigation bar behind a sheet: still there, dimmed, not tappable.
    expect(inBar(find.byIcon(Icons.add)), findsOneWidget);
    expect(chromeOpacity(tester), kToolbarCoveredOpacity);
    await tester.tap(inBar(find.byIcon(Icons.add)), warnIfMissed: false);
    expect(added, 0);

    nav.currentState!.pop();
    await tester.pumpAndSettle();
    expect(chromeOpacity(tester), 1);
    await tester.tap(inBar(find.byIcon(Icons.add)));
    expect(added, 1);
  });

  testWidgets('a dialog on the outer navigator covers a page inside a tab', (
    tester,
  ) async {
    useDuoLandscape(tester);
    final root = GlobalKey<NavigatorState>();
    var added = 0;
    await tester.pumpWidget(
      hostedApp(
        navigatorKey: root,
        home: AdaptiveScaffold(
          body: Navigator(
            onGenerateRoute: (_) => MaterialPageRoute<void>(
              builder: (_) =>
                  page('Tab root', action: Icons.add, onAction: () => added++),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    // The tab page is still on top of its own navigator; only the route that
    // hosts the tabs knows something landed on it.
    showDialog<void>(
      context: root.currentContext!,
      barrierDismissible: false,
      builder: (_) => const AlertDialog(title: Text('Sure?')),
    );
    await tester.pumpAndSettle();

    expect(inBar(find.byIcon(Icons.add)), findsOneWidget);
    expect(chromeOpacity(tester), kToolbarCoveredOpacity);
    await tester.tap(inBar(find.byIcon(Icons.add)), warnIfMissed: false);
    expect(added, 0);

    root.currentState!.pop();
    await tester.pumpAndSettle();
    expect(chromeOpacity(tester), 1);
  });

  testWidgets('an opaque page without a scaffold takes the controls away', (
    tester,
  ) async {
    useDuoLandscape(tester);
    final nav = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      hostedApp(
        navigatorKey: nav,
        home: page('Home', action: Icons.add),
      ),
    );
    await tester.pump();

    nav.currentState!.push(
      MaterialPageRoute<void>(
        builder: (_) => const ColoredBox(color: Colors.black),
      ),
    );
    await tester.pumpAndSettle();
    expect(inBar(find.byIcon(Icons.add)), findsNothing);

    nav.currentState!.pop();
    await tester.pumpAndSettle();
    expect(inBar(find.byIcon(Icons.add)), findsOneWidget);
  });

  testWidgets('a custom leading widget replaces the automatic back button', (
    tester,
  ) async {
    useDuoLandscape(tester);
    final nav = GlobalKey<NavigatorState>();
    await tester.pumpWidget(hostedApp(navigatorKey: nav, home: page('Home')));
    await tester.pump();

    nav.currentState!.push(
      MaterialPageRoute<void>(
        builder: (_) => const AdaptiveScaffold(
          appBar: AdaptiveAppBar(
            title: 'Custom',
            useNativeToolbar: true,
            leading: Icon(Icons.close),
          ),
          body: SizedBox.shrink(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(inBar(find.byIcon(Icons.close)), findsOneWidget);
    expect(inBar(find.byType(DuoBarBackButton)), findsNothing);
  });

  group('item swap follows the route transition', () {
    testWidgets('push: driven by the incoming route, not by a timer', (
      tester,
    ) async {
      useDuoLandscape(tester);
      final nav = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        hostedApp(
          navigatorKey: nav,
          home: page('Home', action: Icons.add),
        ),
      );
      await tester.pump();

      // A deliberately slow route: a fixed-duration swap would be long over.
      final route = PageRouteBuilder<void>(
        transitionDuration: const Duration(seconds: 4),
        reverseTransitionDuration: const Duration(seconds: 4),
        pageBuilder: (_, _, _) => page('Detail', action: Icons.share),
      );
      nav.currentState!.push(route);
      await tester.pump();
      await tester.pump();

      await tester.pump(const Duration(seconds: 1));
      expect(route.animation!.value, closeTo(0.25, 0.05));
      expect(opacityOf(tester, find.byIcon(Icons.add)), inExclusiveRange(0, 1));
      expect(opacityOf(tester, find.byIcon(Icons.share)), 0);

      await tester.pump(const Duration(seconds: 2));
      expect(
        opacityOf(tester, find.byIcon(Icons.share)),
        inExclusiveRange(0, 1),
      );

      await tester.pumpAndSettle();
      expect(opacityOf(tester, find.byIcon(Icons.share)), 1);
      expect(inBar(find.byIcon(Icons.add)), findsNothing);

      // Pop: the same route drives it in reverse.
      nav.currentState!.pop();
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(
        opacityOf(tester, find.byIcon(Icons.share)),
        inExclusiveRange(0, 1),
      );
      await tester.pump(const Duration(seconds: 2));
      expect(opacityOf(tester, find.byIcon(Icons.add)), inExclusiveRange(0, 1));

      await tester.pumpAndSettle();
      expect(opacityOf(tester, find.byIcon(Icons.add)), 1);
      expect(inBar(find.byIcon(Icons.share)), findsNothing);
    });

    testWidgets('a back button both pages show stays put', (tester) async {
      useDuoLandscape(tester);
      final nav = GlobalKey<NavigatorState>();
      await tester.pumpWidget(hostedApp(navigatorKey: nav, home: page('A')));
      await tester.pump();
      nav.currentState!.push(
        MaterialPageRoute<void>(builder: (_) => page('B', action: Icons.add)),
      );
      await tester.pumpAndSettle();
      final backRect = tester.getRect(inBar(find.byType(DuoBarBackButton)));

      nav.currentState!.push(
        MaterialPageRoute<void>(builder: (_) => page('C', action: Icons.share)),
      );
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));

      expect(inBar(find.byType(DuoBarBackButton)), findsOneWidget);
      expect(opacityOf(tester, find.byType(DuoBarBackButton)), 1);
      expect(tester.getRect(inBar(find.byType(DuoBarBackButton))), backRect);
      expect(opacityOf(tester, find.byIcon(Icons.add)), lessThan(1));
      await tester.pumpAndSettle();
    });

    testWidgets('a back swipe is followed under the finger and can cancel', (
      tester,
    ) async {
      useDuoLandscape(tester);
      final nav = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        hostedApp(
          navigatorKey: nav,
          home: page('Home', action: Icons.add),
        ),
      );
      await tester.pump();
      nav.currentState!.push(
        CupertinoPageRoute<void>(
          builder: (_) => page('Detail', action: Icons.share),
        ),
      );
      await tester.pumpAndSettle();

      // Drag from the leading edge, 70% of the way across.
      final gesture = await tester.startGesture(const Offset(4, 300));
      await gesture.moveBy(const Offset(40, 0));
      await gesture.moveBy(Offset(duoLandscape.width * 0.7, 0));
      await tester.pump();
      expect(nav.currentState!.userGestureInProgress, isTrue);
      expect(find.text('body:Detail'), findsOneWidget);
      expect(opacityOf(tester, find.byIcon(Icons.share)), lessThan(1));
      expect(opacityOf(tester, find.byIcon(Icons.add)), greaterThan(0));

      // Drag back towards the start and let go: cancelled, Detail stays.
      await gesture.moveBy(Offset(-duoLandscape.width * 0.65, 0));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.text('body:Detail'), findsOneWidget);
      expect(opacityOf(tester, find.byIcon(Icons.share)), 1);
      expect(inBar(find.byIcon(Icons.add)), findsNothing);

      // A full swipe pops and hands the chrome back.
      final swipe = await tester.startGesture(const Offset(4, 300));
      await swipe.moveBy(const Offset(40, 0));
      await swipe.moveBy(Offset(duoLandscape.width * 0.8, 0));
      await swipe.up();
      await tester.pumpAndSettle();
      expect(find.text('body:Detail'), findsNothing);
      expect(opacityOf(tester, find.byIcon(Icons.add)), 1);
      expect(inBar(find.byIcon(Icons.share)), findsNothing);
    });

    testWidgets('a tab switch has no route to follow and crossfades briefly', (
      tester,
    ) async {
      useDuoLandscape(tester);
      final index = ValueNotifier<int>(0);
      Widget tab(String title, IconData icon) => Navigator(
        onGenerateRoute: (_) =>
            MaterialPageRoute<void>(builder: (_) => page(title, action: icon)),
      );
      await tester.pumpWidget(
        hostedApp(
          home: AdaptiveScaffold(
            body: ValueListenableBuilder<int>(
              valueListenable: index,
              builder: (_, value, _) => IndexedStack(
                index: value,
                children: [tab('Home', Icons.add), tab('Info', Icons.share)],
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(opacityOf(tester, find.byIcon(Icons.add)), 1);

      index.value = 1;
      await tester.pump();
      await tester.pump();
      await tester.pump(kToolbarItemSwapDuration ~/ 2);
      expect(opacityOf(tester, find.byIcon(Icons.share)), lessThan(1));

      await tester.pump(kToolbarItemSwapDuration);
      await tester.pump();
      expect(opacityOf(tester, find.byIcon(Icons.share)), 1);
      expect(inBar(find.byIcon(Icons.add)), findsNothing);
    });
  });

  testWidgets('the folded cover display gets the vertical bar too', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(466, 678);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(right: 84, bottom: 34);
    tester.view.viewPadding = const FakeViewPadding(right: 84, bottom: 34);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(hostedApp(home: page('Home', action: Icons.add)));
    await tester.pump();

    expect(bar, findsOneWidget);
    expect(tester.getRect(bar).right, 466);
    expect(inBar(find.byIcon(Icons.add)), findsOneWidget);
  });

  group('tab bar in the trailing bar', () {
    Widget tabsApp(ValueNotifier<int> index, GlobalKey<NavigatorState> tabNav) {
      return hostedApp(
        home: ValueListenableBuilder<int>(
          valueListenable: index,
          builder: (_, value, _) => AdaptiveScaffold(
            bottomNavigationBar: AdaptiveBottomNavigationBar(
              selectedIndex: value,
              onTap: (i) => index.value = i,
              items: const [
                AdaptiveNavigationDestination(icon: Icons.home, label: 'Home'),
                AdaptiveNavigationDestination(icon: Icons.info, label: 'Info'),
              ],
            ),
            body: Navigator(
              key: tabNav,
              onGenerateRoute: (_) => MaterialPageRoute<void>(
                builder: (_) => page('Root', action: Icons.add),
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('sits at the bottom, below the toolbar items', (tester) async {
      useDuoLandscape(tester);
      final index = ValueNotifier<int>(0);
      await tester.pumpWidget(tabsApp(index, GlobalKey<NavigatorState>()));
      await tester.pump();

      final tabs = tester.getRect(inBar(find.byIcon(Icons.info)));
      final action = tester.getRect(inBar(find.byIcon(Icons.add)));
      expect(tabs.top, greaterThan(action.bottom));
      expect(
        tabs.bottom,
        lessThanOrEqualTo(duoLandscape.height - kDuoBarBottomMargin),
      );

      await tester.tap(inBar(find.byIcon(Icons.info)));
      expect(index.value, 1);
    });

    testWidgets('stays still while pages inside the tabs change', (
      tester,
    ) async {
      useDuoLandscape(tester);
      final tabNav = GlobalKey<NavigatorState>();
      await tester.pumpWidget(tabsApp(ValueNotifier<int>(0), tabNav));
      await tester.pump();
      final rect = tester.getRect(inBar(find.byIcon(Icons.home)));

      tabNav.currentState!.push(
        MaterialPageRoute<void>(builder: (_) => page('Detail')),
      );
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));

      expect(inBar(find.byIcon(Icons.home)), findsOneWidget);
      expect(opacityOf(tester, find.byIcon(Icons.home)), 1);
      expect(tester.getRect(inBar(find.byIcon(Icons.home))), rect);
      await tester.pumpAndSettle();
    });

    testWidgets('leaves with the tabs when a page covers them', (tester) async {
      useDuoLandscape(tester);
      final root = GlobalKey<NavigatorState>();
      final index = ValueNotifier<int>(0);
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: root,
          builder: (context, child) =>
              AdaptiveToolbarHost(debugFold: duoInnerDisplay(), child: child!),
          home: ValueListenableBuilder<int>(
            valueListenable: index,
            builder: (_, value, _) => AdaptiveScaffold(
              appBar: const AdaptiveAppBar(
                title: 'Tabs',
                useNativeToolbar: true,
              ),
              bottomNavigationBar: AdaptiveBottomNavigationBar(
                selectedIndex: value,
                onTap: (i) => index.value = i,
                items: const [
                  AdaptiveNavigationDestination(
                    icon: Icons.home,
                    label: 'Home',
                  ),
                  AdaptiveNavigationDestination(
                    icon: Icons.info,
                    label: 'Info',
                  ),
                ],
              ),
              body: const SizedBox.shrink(),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(inBar(find.byIcon(Icons.home)), findsOneWidget);

      root.currentState!.push(
        MaterialPageRoute<void>(builder: (_) => page('Full screen')),
      );
      await tester.pumpAndSettle();
      expect(inBar(find.byIcon(Icons.home)), findsNothing);

      root.currentState!.pop();
      await tester.pumpAndSettle();
      expect(inBar(find.byIcon(Icons.home)), findsOneWidget);
    });
  });

  testWidgets('one landscape rotation puts the bar on the left', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(678, 466);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(left: 84, bottom: 34);
    tester.view.viewPadding = const FakeViewPadding(left: 84, bottom: 34);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(hostedApp(home: page('Home', action: Icons.add)));
    await tester.pump();

    expect(tester.getRect(bar).left, 0);
    expect(tester.getRect(bar).right, lessThan(678 / 2));
    expect(inBar(find.byIcon(Icons.add)), findsOneWidget);
  });

  testWidgets('toolbar items make room for the tab bar in a short window', (
    tester,
  ) async {
    // The cover display in landscape: the tab bar stays whole and the
    // toolbar keeps its first item plus the overflow menu.
    tester.view.physicalSize = const Size(678, 466);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(right: 84, bottom: 34);
    tester.view.viewPadding = const FakeViewPadding(right: 84, bottom: 34);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => AdaptiveToolbarHost(
          debugFold: FoldableData(
            capabilities: FoldableData.unsupported.capabilities,
            status: FoldableData.unsupported.status,
            angleDegrees: FoldableData.unsupported.angleDegrees,
            regions: const [
              ReservedRegion(
                kind: ReservedRegionKind.occlusion,
                bounds: Rect.fromLTWH(594, 384, 84, 82),
                isActive: true,
              ),
            ],
            displayFeatures: const [],
          ),
          child: child!,
        ),
        home: AdaptiveScaffold(
          appBar: AdaptiveAppBar(
            title: 'Home',
            useNativeToolbar: true,
            actions: [
              for (final icon in [Icons.undo, Icons.redo, Icons.edit])
                AdaptiveAppBarAction(icon: icon, onPressed: () {}),
            ],
          ),
          bottomNavigationBar: AdaptiveBottomNavigationBar(
            selectedIndex: 0,
            onTap: (_) {},
            items: const [
              AdaptiveNavigationDestination(icon: Icons.home, label: 'A'),
              AdaptiveNavigationDestination(icon: Icons.info, label: 'B'),
              AdaptiveNavigationDestination(icon: Icons.person, label: 'C'),
              AdaptiveNavigationDestination(icon: Icons.search, label: 'D'),
            ],
          ),
          body: const SizedBox.shrink(),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(inBar(find.byIcon(Icons.undo)), findsOneWidget);
    expect(inBar(find.byIcon(Icons.edit)), findsNothing);
    expect(inBar(find.byIcon(CupertinoIcons.ellipsis)), findsOneWidget);
    // All four tabs are still there, above the camera at the bottom.
    expect(inBar(find.byIcon(Icons.search)), findsOneWidget);
    expect(
      tester.getRect(inBar(find.byIcon(Icons.search))).bottom,
      lessThan(384),
    );
    expect(
      tester.getRect(inBar(find.byIcon(CupertinoIcons.ellipsis))).bottom,
      lessThan(tester.getRect(inBar(find.byIcon(Icons.home))).top),
    );
  });

  testWidgets('pages learn from the host that it draws their controls', (
    tester,
  ) async {
    useDuoLandscape(tester);
    bool? hosted;
    await tester.pumpWidget(
      hostedApp(
        home: Builder(
          builder: (context) {
            hosted = ToolbarChromeScope.maybeOf(context)?.hostsDuoControls;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(hosted, isTrue);

    // A pose that puts the status bar back on top hands the controls back.
    tester.view.padding = const FakeViewPadding(top: 50, bottom: 34);
    tester.view.viewPadding = const FakeViewPadding(top: 50, bottom: 34);
    await tester.pump();
    expect(hosted, isFalse);
    expect(bar, findsNothing);
  });

  testWidgets('outside the Duo pose the host draws nothing', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => AdaptiveToolbarHost(child: child!),
        home: page('Home', action: Icons.add),
      ),
    );
    await tester.pump();
    expect(bar, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('leading Split View pane: bar on the left, body clear of it', (
    tester,
  ) async {
    useDuoPane(tester, duoLeftPane);
    await tester.pumpWidget(
      hostedApp(
        edge: SystemVerticalBarEdge.left,
        home: page('Home', action: Icons.add, tabs: true),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    final barRect = tester.getRect(bar);
    expect(barRect.left, 0);
    expect(barRect.width, kDuoVerticalBarWidth + kDuoVerticalBarBezelInset);
    expect(inBar(find.byIcon(Icons.add)), findsOneWidget);
    // The tabs are in the bar, not along the bottom of the window.
    expect(inBar(find.byIcon(Icons.home)), findsOneWidget);
    expect(
      tester.getRect(inBar(find.byIcon(Icons.home))).bottom,
      lessThanOrEqualTo(duoSplitPane.height - kDuoBarBottomMargin),
    );
    // Controls start near the top, not 170 pt down waiting for regions that
    // never come.
    expect(tester.getTopLeft(inBar(find.byIcon(Icons.add))).dy, lessThan(80));
    // The title starts to the right of the strip.
    expect(
      tester
          .getTopLeft(
            find.descendant(
              of: find.byType(DuoToolbarTitle),
              matching: find.text('Home'),
            ),
          )
          .dx,
      greaterThanOrEqualTo(kDuoVerticalBarWidth),
    );
  });

  testWidgets('moving between panes keeps the navigator state', (tester) async {
    // The host wraps a navigator of its own, without a GlobalKey: MaterialApp
    // keys its navigator, which would let it survive being moved in the
    // element tree and hide the very thing under test.
    Widget app(SystemVerticalBarEdge? edge) => MaterialApp(
      builder: (context, _) => AdaptiveToolbarHost(
        debugFold: duoInnerDisplay(),
        debugVerticalBarEdge: edge,
        child: Navigator(
          onGenerateRoute: (_) =>
              MaterialPageRoute<void>(builder: (_) => page('Home')),
        ),
      ),
    );
    Future<void> moveTo(
      FakeViewPadding padding,
      SystemVerticalBarEdge? edge,
    ) async {
      tester.view.padding = padding;
      tester.view.viewPadding = padding;
      // The same widget tree, with only the host's inputs changed.
      await tester.pumpWidget(app(edge));
      await tester.pump();
    }

    useDuoPane(tester, duoRightPane);
    await tester.pumpWidget(app(null));
    await tester.pump();

    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.push(
      MaterialPageRoute<void>(
        builder: (_) => page('Detail', body: const _Counter()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('count:0'));
    await tester.pump();
    await tester.tap(find.text('count:1'));
    await tester.pump();
    expect(find.text('count:2'), findsOneWidget);
    final rightBar = tester.getRect(bar);
    expect(rightBar.right, duoSplitPane.width);

    // Swap to the leading pane: the system reserves nothing and the host adds
    // the strip itself; then back, then to a pose with no vertical bar.
    await moveTo(duoLeftPane, SystemVerticalBarEdge.left);
    expect(tester.getRect(bar).left, 0);
    expect(find.text('count:2'), findsOneWidget);

    await moveTo(duoRightPane, SystemVerticalBarEdge.right);
    expect(tester.getRect(bar), rightBar);
    expect(find.text('count:2'), findsOneWidget);

    await moveTo(duoLeftPane, SystemVerticalBarEdge.none);
    expect(bar, findsNothing);
    expect(find.text('count:2'), findsOneWidget);

    await moveTo(duoLeftPane, SystemVerticalBarEdge.left);
    expect(tester.getRect(bar).left, 0);
    expect(find.text('count:2'), findsOneWidget);

    // Still the same route: it pops back to the page below.
    nav.pop();
    await tester.pumpAndSettle();
    expect(find.text('body:Home'), findsOneWidget);
  });

  group('the body of a scaffold in the leading Split View pane', () {
    final bodyText = find.text('body:Home');

    testWidgets('clears the bar the host draws, and consumes the strip', (
      tester,
    ) async {
      useDuoPane(tester, duoLeftPane);
      EdgeInsets? padding;
      await tester.pumpWidget(
        hostedApp(
          edge: SystemVerticalBarEdge.left,
          home: IOS26Scaffold(
            title: 'Home',
            children: [
              Builder(
                builder: (context) {
                  padding = MediaQuery.paddingOf(context);
                  return const Align(
                    alignment: Alignment.topLeft,
                    child: Text('body:Home'),
                  );
                },
              ),
            ],
          ),
        ),
      );
      await tester.pump();

      expect(
        tester.getTopLeft(bodyText).dx,
        greaterThanOrEqualTo(kDuoVerticalBarWidth),
      );
      // Consumed, so a SafeArea in the page does not inset a second time.
      expect(padding!.left, 0);
    });

    testWidgets('with extendBody it runs under the strip and keeps the inset '
        'as padding', (tester) async {
      useDuoPane(tester, duoLeftPane);
      EdgeInsets? padding;
      await tester.pumpWidget(
        hostedApp(
          edge: SystemVerticalBarEdge.left,
          home: IOS26Scaffold(
            title: 'Home',
            extendBody: true,
            children: [
              Builder(
                builder: (context) {
                  padding = MediaQuery.paddingOf(context);
                  return const Align(
                    alignment: Alignment.topLeft,
                    child: Text('body:Home'),
                  );
                },
              ),
            ],
          ),
        ),
      );
      await tester.pump();

      // The body starts at the window edge, under the strip.
      expect(tester.getTopLeft(bodyText).dx, 0);
      // The strip is still padding, so a SafeArea keeps content clear of it.
      expect(padding!.left, kDuoVerticalBarWidth);
    });

    testWidgets('clears the bar it draws itself without a host', (
      tester,
    ) async {
      useDuoPane(tester, duoLeftPane);
      await tester.pumpWidget(
        MaterialApp(
          home: IOS26Scaffold(
            title: 'Home',
            actions: [AdaptiveAppBarAction(icon: Icons.add, onPressed: () {})],
            debugVerticalBarEdge: SystemVerticalBarEdge.left,
            children: const [
              Align(alignment: Alignment.topLeft, child: Text('body:Home')),
            ],
          ),
        ),
      );
      await tester.pump();

      final barRect = tester.getRect(find.byType(DuoVerticalBar));
      expect(barRect.left, 0);
      expect(barRect.width, kDuoVerticalBarWidth + kDuoVerticalBarBezelInset);
      expect(tester.getTopLeft(find.byIcon(Icons.add)).dy, lessThan(80));
      expect(
        tester.getTopLeft(bodyText).dx,
        greaterThanOrEqualTo(kDuoVerticalBarWidth),
      );
      expect(
        tester
            .getTopLeft(
              find.descendant(
                of: find.byType(DuoToolbarTitle),
                matching: find.text('Home'),
              ),
            )
            .dx,
        greaterThanOrEqualTo(kDuoVerticalBarWidth),
      );
    });

    testWidgets('one that draws its own bar under a host takes the host pose', (
      tester,
    ) async {
      useDuoPane(tester, duoLeftPane);
      await tester.pumpWidget(
        hostedApp(
          edge: SystemVerticalBarEdge.left,
          home: IOS26Scaffold(
            title: 'Home',
            useFixedToolbar: false,
            actions: [AdaptiveAppBarAction(icon: Icons.add, onPressed: () {})],
            children: const [
              Align(alignment: Alignment.topLeft, child: Text('body:Home')),
            ],
          ),
        ),
      );
      await tester.pump();

      final ownBar = find.byType(DuoVerticalBar);
      expect(ownBar, findsOneWidget);
      expect(tester.getRect(ownBar).left, 0);
      // The strip is bar-only: no waiting for regions (170 pt fallback).
      expect(
        tester
            .getTopLeft(
              find.descendant(of: ownBar, matching: find.byIcon(Icons.add)),
            )
            .dy,
        lessThan(80),
      );
      // The host already added the strip; the scaffold must not add it again.
      expect(tester.getTopLeft(bodyText).dx, kDuoVerticalBarWidth);
    });

    testWidgets('a scaffold nested in it does not inset a second time', (
      tester,
    ) async {
      useDuoPane(tester, duoLeftPane);
      await tester.pumpWidget(
        MaterialApp(
          home: IOS26Scaffold(
            debugVerticalBarEdge: SystemVerticalBarEdge.left,
            children: [
              IOS26Scaffold(
                debugVerticalBarEdge: SystemVerticalBarEdge.left,
                children: const [
                  Align(alignment: Alignment.topLeft, child: Text('body:Home')),
                ],
              ),
            ],
          ),
        ),
      );
      await tester.pump();

      expect(tester.getTopLeft(bodyText).dx, kDuoVerticalBarWidth);
    });
  });

  group('the top bar on the open iPhone Duo in portrait', () {
    // Portrait inner display: the safe area starts below the status island,
    // but the system puts top bars in the island's row.
    const safeAreaTop = 82.0;
    const systemBarTop = 24.0;

    Future<(EdgeInsets, EdgeInsets)> pumpPortrait(
      WidgetTester tester, {
      double? barTop,
    }) async {
      tester.view.physicalSize = const Size(669, 951);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(top: safeAreaTop, bottom: 34);
      tester.view.viewPadding = const FakeViewPadding(
        top: safeAreaTop,
        bottom: 34,
      );
      addTearDown(tester.view.reset);
      EdgeInsets? bodyPadding;
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => AdaptiveToolbarHost(
            debugFold: duoInnerDisplay(),
            debugTopBarTop: barTop,
            child: child!,
          ),
          home: IOS26Scaffold(
            title: 'Home',
            children: [
              Builder(
                builder: (context) {
                  bodyPadding = MediaQuery.paddingOf(context);
                  return const SizedBox.shrink();
                },
              ),
            ],
          ),
        ),
      );
      await tester.pump();
      final toolbarPadding = MediaQuery.viewPaddingOf(
        tester.element(find.byType(HostedTopToolbar)),
      );
      return (toolbarPadding, bodyPadding!);
    }

    testWidgets('sits in the status row, with content right below it', (
      tester,
    ) async {
      final (toolbar, body) = await pumpPortrait(tester, barTop: systemBarTop);
      expect(toolbar.top, systemBarTop);
      expect(body.top, systemBarTop + kToolbarContentHeight);
    });

    testWidgets('keeps the safe area top without a system bar position', (
      tester,
    ) async {
      final (toolbar, body) = await pumpPortrait(tester);
      expect(toolbar.top, safeAreaTop);
      expect(body.top, safeAreaTop + kToolbarContentHeight);
    });
  });
}
