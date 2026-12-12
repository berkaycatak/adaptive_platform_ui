import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AdaptiveAlertDialogInput.show', () {
    testWidgets('show returns the value passed to Navigator.pop', (
      tester,
    ) async {
      late Future<bool?> result;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () {
                result = AdaptiveAlertDialog.showWithResult<bool>(
                  context: context,
                  title: 'Confirm',
                  actionsBuilder: (context) => [
                    AlertAction(
                      title: 'Cancel',
                      style: AlertActionStyle.cancel,
                      onPressed: () => Navigator.of(context).pop(false),
                    ),
                    AlertAction(
                      title: 'OK',
                      style: AlertActionStyle.defaultAction,
                      onPressed: () => Navigator.of(context).pop(true),
                    ),
                  ],
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(await result, isTrue);
    });
  });

  group('AdaptiveAlertDialog.show', () {
    Future<void> pumpApp(WidgetTester tester) => tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Column(
            children: [
              ElevatedButton(
                onPressed: () => AdaptiveAlertDialog.show(
                  context: context,
                  title: 'Go?',
                  actions: [
                    AlertAction(
                      title: 'Cancel',
                      style: AlertActionStyle.cancel,
                      onPressed: () {},
                    ),
                    AlertAction(
                      title: 'Go',
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const Scaffold(body: Text('page')),
                        ),
                      ),
                    ),
                  ],
                ),
                child: const Text('Open'),
              ),
            ],
          ),
        ),
      ),
    );

    testWidgets('an action that leaves the dialog alone closes it', (
      tester,
    ) async {
      await pumpApp(tester);
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('Go?'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Go?'), findsNothing);
    });

    testWidgets('an action that pushes a page leaves no dialog underneath', (
      tester,
    ) async {
      await pumpApp(tester);
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Go'));
      await tester.pumpAndSettle();
      expect(find.text('page'), findsOneWidget);

      Navigator.of(tester.element(find.text('page'))).pop();
      await tester.pumpAndSettle();
      expect(find.text('Go?'), findsNothing);

      // The page below is live again
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('Go?'), findsOneWidget);
    });
  });

  group('AdaptiveAlertDialog Material layout', () {
    testWidgets('a long message fits a short screen at big text sizes', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => AdaptiveAlertDialog.show(
                context: context,
                title: 'Delete account?',
                message: 'This removes your profile, posts and messages. ' * 6,
                actions: [
                  AlertAction(
                    title: 'Cancel',
                    style: AlertActionStyle.cancel,
                    onPressed: () {},
                  ),
                  AlertAction(
                    title: 'Delete',
                    style: AlertActionStyle.destructive,
                    onPressed: () {},
                  ),
                ],
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      // Without scrolling, the content overflows and pushes the buttons off
      expect(tester.takeException(), isNull);
      expect(find.text('Delete'), findsOneWidget);
      // Material 3 starts the message at the same edge as the title
      final message = tester.widget<Text>(find.textContaining('This removes'));
      expect(message.textAlign, isNot(TextAlign.center));
    });
  });
}
