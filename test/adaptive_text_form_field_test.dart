import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final ios in [false, true]) {
    group('AdaptiveTextFormField (${ios ? 'iOS' : 'Material'})', () {
      setUp(() => PlatformInfo.debugIsIOSOverride = ios);
      tearDown(() => PlatformInfo.debugIsIOSOverride = null);

      Widget app(Widget w) => MaterialApp(
        home: Scaffold(
          body: Center(child: Form(child: w)),
        ),
      );

      String visible(WidgetTester t) =>
          t.widget<EditableText>(find.byType(EditableText)).controller.text;

      testWidgets('displays initialValue', (t) async {
        await t.pumpWidget(
          app(const AdaptiveTextFormField(initialValue: 'Lome')),
        );
        expect(visible(t), 'Lome');
      });

      testWidgets('saves prefilled text before the first edit', (t) async {
        final controller = TextEditingController(text: 'Lome');
        addTearDown(controller.dispose);
        String? saved;
        await t.pumpWidget(
          app(
            AdaptiveTextFormField(
              controller: controller,
              onSaved: (v) => saved = v,
            ),
          ),
        );
        t.state<FormState>(find.byType(Form)).save();
        expect(saved, 'Lome');
      });

      testWidgets('validates programmatic edits', (t) async {
        final controller = TextEditingController();
        addTearDown(controller.dispose);
        await t.pumpWidget(
          app(
            AdaptiveTextFormField(
              controller: controller,
              validator: (v) => v == 'Lome' ? null : 'missing',
            ),
          ),
        );
        controller.text = 'Lome';
        await t.pump();
        expect(t.state<FormState>(find.byType(Form)).validate(), isTrue);
      });

      testWidgets('reset clears visible text', (t) async {
        await t.pumpWidget(app(const AdaptiveTextFormField()));
        await t.enterText(find.byType(EditableText), 'Lome');
        t.state<FormState>(find.byType(Form)).reset();
        await t.pump();
        expect(visible(t), '');
      });

      testWidgets('reset restores the initial text and saved value', (t) async {
        String? saved;
        await t.pumpWidget(
          app(
            AdaptiveTextFormField(
              initialValue: 'Lome',
              onSaved: (v) => saved = v,
            ),
          ),
        );
        await t.enterText(find.byType(EditableText), 'Kara');
        final form = t.state<FormState>(find.byType(Form));
        form.reset();
        await t.pump();
        form.save();
        expect(visible(t), 'Lome');
        expect(saved, 'Lome');
      });

      testWidgets('only the current controller drives the form', (t) async {
        final first = TextEditingController(text: 'A');
        final second = TextEditingController(text: 'B');
        addTearDown(first.dispose);
        addTearDown(second.dispose);
        String? saved;
        Widget field(TextEditingController? controller) => app(
          AdaptiveTextFormField(
            controller: controller,
            onSaved: (v) => saved = v,
          ),
        );
        await t.pumpWidget(field(first));
        await t.pumpWidget(field(second));
        first.text = 'stale';
        final form = t.state<FormState>(find.byType(Form));
        form.save();
        expect(saved, 'B');
        await t.pumpWidget(field(null));
        second.text = 'detached';
        await t.pump();
        expect(visible(t), 'B');
        await t.enterText(find.byType(EditableText), 'C');
        form.save();
        expect(saved, 'C');
        await t.pumpWidget(field(first));
        form.save();
        expect(saved, 'stale');
        await t.pumpWidget(const SizedBox.shrink());
        first.clear();
        expect(t.takeException(), isNull);
      });

      testWidgets('programmatic changes revalidate without firing onChanged', (
        t,
      ) async {
        final controller = TextEditingController();
        addTearDown(controller.dispose);
        final changes = <String>[];
        await t.pumpWidget(
          app(
            AdaptiveTextFormField(
              controller: controller,
              onChanged: changes.add,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (v) => v == 'valid' ? null : 'invalid',
            ),
          ),
        );
        expect(find.text('invalid'), findsNothing);
        controller.text = 'bad';
        await t.pumpAndSettle();
        expect(find.text('invalid'), findsOneWidget);
        expect(changes, isEmpty);
        await t.enterText(find.byType(EditableText), 'valid');
        await t.pumpAndSettle();
        expect(changes, ['valid']);
        expect(find.text('invalid'), findsNothing);
      });
    });
  }

  testWidgets('iOS reset restores controller text across parent rebuilds', (
    t,
  ) async {
    PlatformInfo.debugIsIOSOverride = true;
    addTearDown(() => PlatformInfo.debugIsIOSOverride = null);
    final controller = TextEditingController(text: 'original');
    addTearDown(controller.dispose);
    String? saved;
    final valuesDuringReset = <Object?>[];
    final key = GlobalKey<FormState>();
    Widget build() => MaterialApp(
      home: Scaffold(
        body: Form(
          key: key,
          onChanged: () =>
              valuesDuringReset.add(key.currentState!.fields.single.value),
          child: AdaptiveTextFormField(
            controller: controller,
            onSaved: (v) => saved = v,
          ),
        ),
      ),
    );
    await t.pumpWidget(build());
    controller.text = 'edited';
    await t.pumpWidget(build());
    final form = t.state<FormState>(find.byType(Form));
    valuesDuringReset.clear();
    form.reset();
    form.save();
    expect(valuesDuringReset, everyElement('original'));
    expect(controller.text, 'original');
    expect(saved, 'original');
  });
}
