import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:super_tooltip/super_tooltip.dart';

void main() {
  final bubble = find.byKey(SuperTooltip.bubbleKey);
  late SuperTooltipController controller;

  setUp(() => controller = SuperTooltipController());
  tearDown(() => controller.dispose());

  Widget app({
    required bool useRootOverlay,
    required Widget content,
    SuperTooltipController? replacement,
    TooltipStyle style = const TooltipStyle(),
  }) {
    return MaterialApp(
      home: Center(
        child: SuperTooltip(
          controller: replacement ?? controller,
          useRootOverlay: useRootOverlay,
          style: style,
          content: content,
          child: const SizedBox(height: 40, width: 100),
        ),
      ),
    );
  }

  Future<void> show(WidgetTester tester, Widget widget) async {
    await tester.pumpWidget(widget);
    unawaited(controller.showTooltip());
    await tester.pumpAndSettle();
    expect(bubble, findsOneWidget);
  }

  Color? bubbleColor(WidgetTester tester) {
    final decoration = tester.widget<Container>(bubble).decoration;
    return (decoration! as ShapeDecoration).color;
  }

  for (final useRootOverlay in [false, true]) {
    group('useRootOverlay: $useRootOverlay', () {
      testWidgets('an open tooltip shows new content', (tester) async {
        await show(
          tester,
          app(useRootOverlay: useRootOverlay, content: const Text('before')),
        );

        await tester.pumpWidget(
          app(useRootOverlay: useRootOverlay, content: const Text('after')),
        );
        await tester.pump();

        expect(find.text('before'), findsNothing);
        expect(find.text('after'), findsOneWidget);
      });

      testWidgets('a button inside the tooltip can change its content', (
        tester,
      ) async {
        var count = 0;
        await show(
          tester,
          StatefulBuilder(
            builder: (context, setState) => app(
              useRootOverlay: useRootOverlay,
              content: TextButton(
                onPressed: () => setState(() => count++),
                child: Text('count $count'),
              ),
            ),
          ),
        );

        await tester.tap(find.text('count 0'));
        await tester.pumpAndSettle();

        expect(find.text('count 1'), findsOneWidget);
      });

      testWidgets('an open tooltip resizes to its new content', (tester) async {
        await show(
          tester,
          app(
            useRootOverlay: useRootOverlay,
            content: const SizedBox(height: 40, width: 100),
          ),
        );
        final before = tester.getRect(bubble);

        await tester.pumpWidget(
          app(
            useRootOverlay: useRootOverlay,
            content: const SizedBox(height: 90, width: 100),
          ),
        );
        await tester.pump();

        final after = tester.getRect(bubble);
        expect(after.height, before.height + 50);
        expect(after.top, before.top);
      });

      testWidgets('an open tooltip picks up a new style', (tester) async {
        const content = SizedBox(height: 40, width: 100);
        await show(
          tester,
          app(
            useRootOverlay: useRootOverlay,
            content: content,
            style: const TooltipStyle(backgroundColor: Colors.red),
          ),
        );
        expect(bubbleColor(tester), Colors.red);

        await tester.pumpWidget(
          app(
            useRootOverlay: useRootOverlay,
            content: content,
            style: const TooltipStyle(backgroundColor: Colors.green),
          ),
        );
        await tester.pump();

        expect(bubbleColor(tester), Colors.green);
      });

      testWidgets('removing the tooltip right after an update is safe', (
        tester,
      ) async {
        await show(
          tester,
          app(useRootOverlay: useRootOverlay, content: const Text('before')),
        );

        await tester.pumpWidget(
          app(useRootOverlay: useRootOverlay, content: const Text('after')),
        );
        await tester.pumpWidget(const MaterialApp(home: SizedBox()));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(bubble, findsNothing);
      });

      testWidgets('an open tooltip follows its new controller', (tester) async {
        final replacement = SuperTooltipController();
        addTearDown(replacement.dispose);
        const content = SizedBox(height: 40, width: 100);
        await show(
          tester,
          app(useRootOverlay: useRootOverlay, content: content),
        );

        await tester.pumpWidget(
          app(
            useRootOverlay: useRootOverlay,
            content: content,
            replacement: replacement,
          ),
        );
        await tester.pump();
        await tester.tapAt(const Offset(5, 5));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(bubble, findsNothing);
      });
    });
  }
}
