import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUp(() => PlatformInfo.debugIsIOSOverride = true);
  tearDown(() => PlatformInfo.debugIsIOSOverride = null);
  for (final direction in TextDirection.values) {
    testWidgets('iOS long values fit a narrow tile at 200% ($direction)', (
      t,
    ) async {
      var taps = 0;
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: MediaQuery(
                data: const MediaQueryData(textScaler: TextScaler.linear(2)),
                child: Directionality(
                  textDirection: direction,
                  child: SizedBox(
                    width: 320,
                    child: AdaptiveListTile(
                      leading: const Icon(Icons.settings),
                      title: const Text('Préférences de notification'),
                      subtitle: const Text('Fréquence'),
                      trailing: const Text('Automatiquement'),
                      onTap: () => taps++,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      expect(t.takeException(), isNull);
      final tile = t.getRect(find.byType(AdaptiveListTile));
      final value = t.getRect(find.text('Automatiquement'));
      expect(tile.contains(value.center), isTrue);
      expect(value.left, greaterThanOrEqualTo(tile.left));
      expect(value.right, lessThanOrEqualTo(tile.right));
      expect(
        value.top,
        greaterThanOrEqualTo(t.getBottomLeft(find.text('Fréquence')).dy),
      );
      await t.tap(find.text('Automatiquement'));
      expect(taps, 1);
    });
  }
  testWidgets(
    'iOS short values stay on one row and custom trailing controls work',
    (t) async {
      var taps = 0;
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AdaptiveListTile(
              title: const Text('Title'),
              trailing: IconButton(
                onPressed: () => taps++,
                icon: const Icon(Icons.add),
              ),
            ),
          ),
        ),
      );
      expect(
        t.getCenter(find.text('Title')).dy,
        closeTo(t.getCenter(find.byIcon(Icons.add)).dy, 1),
      );
      expect(
        t.getRect(find.byIcon(Icons.add)).left,
        greaterThan(t.getRect(find.text('Title')).right),
      );
      await t.tap(find.byIcon(Icons.add));
      expect(taps, 1);
    },
  );
}
