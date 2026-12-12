import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:adaptive_platform_ui/src/toolbar/hosted_duo_bar.dart';
import 'package:adaptive_platform_ui/src/toolbar/hosted_top_toolbar.dart';
import 'package:adaptive_platform_ui/src/toolbar/toolbar_chrome_scope.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageRoute;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foldable/foldable.dart';

/// Forces the chrome on (there is no iOS 26 in a widget test); the insets
/// stay those of an ordinary iPhone, so this is not the Duo pose.
FoldableData forcedChrome() => FoldableData(
  capabilities: FoldableData.unsupported.capabilities,
  status: FoldableData.unsupported.status,
  angleDegrees: FoldableData.unsupported.angleDegrees,
  regions: const [],
  displayFeatures: const [],
);

Widget page(String title, {IconData? action, VoidCallback? onAction}) =>
    AdaptiveScaffold(
      appBar: AdaptiveAppBar(
        title: title,
        useNativeToolbar: true,
        actions: [
          if (action != null)
            AdaptiveAppBarAction(icon: action, onPressed: onAction ?? () {}),
        ],
      ),
      body: Center(child: Text('body:$title')),
    );

Widget hostedApp({
  required Widget home,
  GlobalKey<NavigatorState>? navigatorKey,
  TextDirection textDirection = TextDirection.ltr,
}) => MaterialApp(
  navigatorKey: navigatorKey,
  builder: (context, child) => Directionality(
    textDirection: textDirection,
    child: AdaptiveToolbarHost(debugFold: forcedChrome(), child: child!),
  ),
  home: home,
);

void usePhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(402, 874);
  tester.view.devicePixelRatio = 1;
  tester.view.padding = const FakeViewPadding(top: 62, bottom: 34);
  tester.view.viewPadding = const FakeViewPadding(top: 62, bottom: 34);
  addTearDown(tester.view.reset);
}

Finder get bar => find.byType(HostedTopToolbar);
Finder inBar(Finder finder) => find.descendant(of: bar, matching: finder);

/// Opacity of the page layer (or shared back layer) [finder] is drawn in.
double opacityOf(WidgetTester tester, Finder finder) => tester
    .widget<FadeTransition>(
      find
          .ancestor(
            of: inBar(finder),
            // Layers are keyed; the buttons' own press feedback fades are not.
            matching: find.byWidgetPredicate(
              (w) => w is FadeTransition && w.key != null,
            ),
          )
          .first,
    )
    .opacity
    .value;

Finder get backButton => inBar(find.byType(AdaptiveButton));

void main() {
  group('HostedTopToolbar', () {
    testWidgets(
      'long titles reserve the shared back button in the native bar',
      (tester) async {
        usePhone(tester);
        tester.view.display.size = tester.view.physicalSize;
        addTearDown(tester.view.display.resetSize);
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform_views,
          (_) async => null,
        );
        final nav = GlobalKey<NavigatorState>();
        await tester.pumpWidget(
          hostedApp(navigatorKey: nav, home: page('Home')),
        );
        await tester.pumpAndSettle();
        Map nativeItems() =>
            tester
                    .widget<UiKitView>(inBar(find.byType(UiKitView)))
                    .creationParams
                as Map;
        expect(nativeItems(), isNot(contains('backButtonWidth')));

        const title =
            'A long example title that takes up the entire navigation bar';
        nav.currentState!.push(
          MaterialPageRoute<void>(builder: (_) => page(title)),
        );
        await tester.pumpAndSettle();
        expect(nativeItems()['title'], title);
        expect(
          nativeItems()['backButtonWidth'],
          tester.getSize(backButton).width,
        );

        nav.currentState!.push(
          MaterialPageRoute<void>(
            builder: (_) => const AdaptiveScaffold(
              appBar: AdaptiveAppBar(
                titleWidget: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final label = tester.getRect(inBar(find.text(title)));
        expect(label.left, greaterThan(tester.getRect(backButton).right));
        expect(label.center.dx, tester.getCenter(bar).dx);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );

    testWidgets(
      'back button stays at left:16 on iPhone even when display size differs '
      '(Display Zoom / iPhone mini scale-factor mismatch)',
      (tester) async {
        usePhone(tester);
        // Display Zoom: the display is about 4.8% larger than the viewport
        // in both axes, which used to pass for a windowed iPad.
        tester.view.display.size = const Size(421, 916);
        addTearDown(tester.view.display.resetSize);
        final nav = GlobalKey<NavigatorState>();
        await tester.pumpWidget(
          hostedApp(navigatorKey: nav, home: page('Home')),
        );
        await tester.pump();
        nav.currentState!.push(
          MaterialPageRoute<void>(builder: (_) => page('Detail')),
        );
        await tester.pumpAndSettle();

        // Must be at 16, not 78 (16 + 62).
        expect(tester.getRect(backButton).left, 16);
      },
    );

    testWidgets('back moves past the window controls in a windowed iPad app', (
      tester,
    ) async {
      // A 500x800 window on a 2048x2732 display at 2x: the viewport no longer
      // has the display's shape, unlike Display Zoom, which scales both axes.
      tester.view.physicalSize = const Size(1000, 1600);
      tester.view.devicePixelRatio = 2;
      tester.view.padding = const FakeViewPadding(top: 48, bottom: 40);
      tester.view.viewPadding = const FakeViewPadding(top: 48, bottom: 40);
      addTearDown(tester.view.reset);
      tester.view.display.size = const Size(2048, 2732);
      addTearDown(tester.view.display.resetSize);
      final nav = GlobalKey<NavigatorState>();
      await tester.pumpWidget(hostedApp(navigatorKey: nav, home: page('Home')));
      await tester.pump();
      nav.currentState!.push(
        MaterialPageRoute<void>(builder: (_) => page('Detail')),
      );
      await tester.pumpAndSettle();

      expect(tester.getRect(backButton).left, 16 + 62);
    });

    testWidgets('back stays at left:16 on the open iPhone Duo', (tester) async {
      // iOS 27.1 reports the cover display (1398x2034 at 3x) while the app
      // fills the inner display (669x951 at 3x). The shapes differ, which
      // used to pass for a window, but a window is never larger than its
      // display.
      tester.view.physicalSize = const Size(2007, 2853);
      tester.view.devicePixelRatio = 3;
      tester.view.padding = const FakeViewPadding(top: 246, bottom: 102);
      tester.view.viewPadding = const FakeViewPadding(top: 246, bottom: 102);
      addTearDown(tester.view.reset);
      tester.view.display.size = const Size(1398, 2034);
      addTearDown(tester.view.display.resetSize);
      final nav = GlobalKey<NavigatorState>();
      await tester.pumpWidget(hostedApp(navigatorKey: nav, home: page('Home')));
      await tester.pump();
      nav.currentState!.push(
        MaterialPageRoute<void>(builder: (_) => page('Detail')),
      );
      await tester.pumpAndSettle();

      expect(tester.getRect(backButton).left, 16);
    });

    testWidgets('back sits at the trailing edge in a right-to-left app', (
      tester,
    ) async {
      usePhone(tester);
      tester.view.display.size = tester.view.physicalSize;
      addTearDown(tester.view.display.resetSize);
      final nav = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        hostedApp(
          navigatorKey: nav,
          home: page('Home'),
          textDirection: TextDirection.rtl,
        ),
      );
      await tester.pump();
      nav.currentState!.push(
        MaterialPageRoute<void>(builder: (_) => page('Detail')),
      );
      await tester.pumpAndSettle();

      // 16 points in from the right edge of the 402 wide phone, mirroring
      // the 16 from the left in a left-to-right app.
      expect(tester.getRect(backButton).right, 402 - 16);
    });

    testWidgets('back fills the toolbar height and is tappable near its edge', (
      tester,
    ) async {
      usePhone(tester);
      tester.view.display.size = tester.view.physicalSize;
      addTearDown(tester.view.display.resetSize);
      final nav = GlobalKey<NavigatorState>();
      await tester.pumpWidget(hostedApp(navigatorKey: nav, home: page('Home')));
      await tester.pump();
      nav.currentState!.push(
        MaterialPageRoute<void>(builder: (_) => page('Detail')),
      );
      await tester.pumpAndSettle();

      final rect = tester.getRect(backButton);
      expect(rect.size, const Size(44, 44));
      expect(rect.topLeft, const Offset(16, 62));
      expect(rect.bottom, 62 + kHostedToolbarHeight);
      final button = tester.widget<AdaptiveButton>(backButton);
      expect(button.size, AdaptiveButtonSize.large);
      expect(button.useSmoothRectangleBorder, isFalse);

      // This point is above the old 38-point button's bounds.
      await tester.tapAt(rect.topCenter + const Offset(0, 1));
      await tester.pumpAndSettle();
      expect(find.text('body:Detail'), findsNothing);
      expect(backButton, findsNothing);
    });

    testWidgets('one fixed bar at the top shows the page in front', (
      tester,
    ) async {
      usePhone(tester);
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
      expect(find.byType(HostedDuoBar), findsNothing);
      expect(inBar(find.text('Home')), findsOneWidget);
      expect(backButton, findsNothing);
      final rect = tester.getRect(
        find.descendant(of: bar, matching: find.byType(SizedBox)).first,
      );
      expect(rect.top, 0);
      expect(rect.height, kHostedToolbarHeight + 62);

      await tester.tap(inBar(find.byIcon(Icons.add)));
      expect(added, 1);

      nav.currentState!.push(
        MaterialPageRoute<void>(
          builder: (_) => page('Detail', action: Icons.share),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Mid-transition: the bar has not moved; it is handing over from the
      // outgoing page's items to the incoming page's.
      expect(
        tester.getRect(
          find.descendant(of: bar, matching: find.byType(SizedBox)).first,
        ),
        rect,
      );
      expect(opacityOf(tester, find.text('Home')), lessThan(1));
      expect(opacityOf(tester, find.text('Detail')), lessThan(1));
      await tester.pumpAndSettle();
      expect(inBar(find.text('Home')), findsNothing);
      expect(opacityOf(tester, find.text('Detail')), 1);

      // Back is performed on the owner's navigator.
      await tester.tap(backButton);
      await tester.pumpAndSettle();
      expect(find.text('body:Detail'), findsNothing);
      expect(inBar(find.text('Home')), findsOneWidget);
    });

    testWidgets('outgoing items leave before incoming ones arrive', (
      tester,
    ) async {
      usePhone(tester);
      final nav = GlobalKey<NavigatorState>();
      await tester.pumpWidget(hostedApp(navigatorKey: nav, home: page('Home')));
      await tester.pump();

      final route = PageRouteBuilder<void>(
        transitionDuration: const Duration(seconds: 4),
        reverseTransitionDuration: const Duration(seconds: 4),
        pageBuilder: (_, _, _) => page('Detail'),
      );
      nav.currentState!.push(route);
      await tester.pump();
      await tester.pump();

      // A quarter in: the old title is fading, the new one has not started.
      await tester.pump(const Duration(seconds: 1));
      expect(opacityOf(tester, find.text('Home')), inExclusiveRange(0, 1));
      expect(opacityOf(tester, find.text('Detail')), 0);

      // Three quarters in: the old one is gone, the new one is arriving.
      await tester.pump(const Duration(seconds: 2));
      expect(opacityOf(tester, find.text('Home')), 0);
      expect(opacityOf(tester, find.text('Detail')), inExclusiveRange(0, 1));
      await tester.pumpAndSettle();
    });

    testWidgets('a back button both pages show stays put', (tester) async {
      usePhone(tester);
      final nav = GlobalKey<NavigatorState>();
      await tester.pumpWidget(hostedApp(navigatorKey: nav, home: page('A')));
      await tester.pump();
      nav.currentState!.push(
        MaterialPageRoute<void>(builder: (_) => page('B')),
      );
      await tester.pumpAndSettle();
      final backRect = tester.getRect(backButton);

      nav.currentState!.push(
        MaterialPageRoute<void>(builder: (_) => page('C')),
      );
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));

      expect(backButton, findsOneWidget);
      expect(opacityOf(tester, find.byType(AdaptiveButton)), 1);
      expect(tester.getRect(backButton), backRect);
      expect(opacityOf(tester, find.text('B')), lessThan(1));
      await tester.pumpAndSettle();
    });

    testWidgets(
      'a back swipe reversed again and again keeps semantics intact',
      (tester) async {
        // A screen reader is on, so semantics nodes exist for the bar. Each
        // page layer is a FadeTransition; one that reaches zero opacity used
        // to drop its semantics and restore them when the swipe came back,
        // which tripped SemanticsNode._replaceChildren mid gesture.
        usePhone(tester);
        final semantics = tester.ensureSemantics();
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

        final gesture = await tester.startGesture(const Offset(4, 300));
        await gesture.moveBy(const Offset(40, 0));
        for (var i = 0; i < 4; i++) {
          // All the way across, so the leaving layer hits zero opacity, and
          // back to the start, a few times without lifting the finger.
          await gesture.moveBy(const Offset(360, 0));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 16));
          await gesture.moveBy(const Offset(-360, 0));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 16));
          expect(tester.takeException(), isNull, reason: 'pass $i');
        }
        await gesture.up();
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('body:Detail'), findsOneWidget);

        // The hidden page's bar is not read out while it is hidden.
        expect(
          find.descendant(of: bar, matching: find.byIcon(Icons.add)),
          findsNothing,
        );
        semantics.dispose();
      },
    );

    testWidgets('pages are told the host draws their toolbar', (tester) async {
      usePhone(tester);
      ToolbarChromeScope? scope;
      await tester.pumpWidget(
        hostedApp(
          home: Builder(
            builder: (context) {
              scope = ToolbarChromeScope.maybeOf(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(scope?.hostsToolbar, isTrue);
      expect(scope?.hostsDuoControls, isFalse);
    });

    testWidgets('a title with a subtitle is drawn by Flutter and blended', (
      tester,
    ) async {
      usePhone(tester);
      await tester.pumpWidget(
        hostedApp(
          home: const AdaptiveScaffold(
            appBar: AdaptiveAppBar(
              title: 'Inbox',
              subtitle: '3 unread',
              useNativeToolbar: true,
            ),
            body: SizedBox.shrink(),
          ),
        ),
      );
      await tester.pump();
      expect(inBar(find.text('3 unread')), findsOneWidget);
    });

    testWidgets('a page without a toolbar empties the bar', (tester) async {
      usePhone(tester);
      final nav = GlobalKey<NavigatorState>();
      await tester.pumpWidget(hostedApp(navigatorKey: nav, home: page('Home')));
      await tester.pump();

      nav.currentState!.push(
        MaterialPageRoute<void>(
          builder: (_) => const AdaptiveScaffold(body: SizedBox.shrink()),
        ),
      );
      await tester.pumpAndSettle();
      expect(bar, findsOneWidget);
      expect(inBar(find.text('Home')), findsNothing);

      nav.currentState!.pop();
      await tester.pumpAndSettle();
      expect(inBar(find.text('Home')), findsOneWidget);
    });

    testWidgets('a Flutter-drawn bar opens an action\'s menu', (tester) async {
      usePhone(tester);
      final selected = <String>[];
      await tester.pumpWidget(
        hostedApp(
          home: AdaptiveScaffold(
            appBar: AdaptiveAppBar(
              title: 'Game',
              useNativeToolbar: true,
              actions: [
                AdaptiveAppBarAction(
                  icon: Icons.more_horiz,
                  label: 'More',
                  menuItems: const [
                    AdaptivePopupMenuItem(label: 'Hide game'),
                    AdaptivePopupMenuItem(label: 'Report'),
                  ],
                  onMenuItemSelected: (_, item) => selected.add(item.label),
                ),
              ],
            ),
            body: const SizedBox.shrink(),
          ),
        ),
      );
      await tester.pump();

      await tester.tap(inBar(find.byIcon(Icons.more_horiz)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Report'));
      await tester.pumpAndSettle();

      expect(selected, ['Report']);
    });

    testWidgets('on iPhone Duo the top bar keeps the title only', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(951, 669);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(right: 84, bottom: 34);
      tester.view.viewPadding = const FakeViewPadding(right: 84, bottom: 34);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(hostedApp(home: page('Home', action: Icons.add)));
      await tester.pump();

      expect(inBar(find.text('Home')), findsOneWidget);
      expect(inBar(find.byIcon(Icons.add)), findsNothing);
      expect(
        find.descendant(
          of: find.byType(HostedDuoBar),
          matching: find.byIcon(Icons.add),
        ),
        findsOneWidget,
      );
    });
  });
}
