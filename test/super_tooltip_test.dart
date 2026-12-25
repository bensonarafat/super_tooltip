import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:super_tooltip/src/shape_overlay.dart';
import 'package:super_tooltip/super_tooltip.dart';

const _childKey = Key('child');

Widget _app(Widget child) {
  return MaterialApp(
    home: Scaffold(body: Center(child: child)),
  );
}

SuperTooltip _tooltip({
  required SuperTooltipController controller,
  bool useRootOverlay = false,
  TooltipStyle style = const TooltipStyle(),
  TooltipDirection direction = TooltipDirection.down,
  TouchThroughAreaBuilder? touchThroughAreaBuilder,
  Rect? touchThroughArea,
  CloseButtonConfiguration closeButtonConfig = const CloseButtonConfiguration(),
}) {
  return SuperTooltip(
    controller: controller,
    useRootOverlay: useRootOverlay,
    style: style,
    positionConfig: PositionConfiguration(preferredDirection: direction),
    touchThroughAreaBuilder: touchThroughAreaBuilder,
    // ignore: deprecated_member_use_from_same_package
    touchThroughArea: touchThroughArea,
    closeButtonConfig: closeButtonConfig,
    content: const Text('Tooltip content'),
    child: const SizedBox(key: _childKey, width: 40, height: 40),
  );
}

ShapeOverlay _barrierShape(WidgetTester tester) {
  final container = tester.widget<Container>(find.byKey(SuperTooltip.barrierKey));
  return (container.decoration! as ShapeDecoration).shape as ShapeOverlay;
}

void main() {
  group('show / hide', () {
    for (final useRootOverlay in [false, true]) {
      testWidgets('works with useRootOverlay: $useRootOverlay', (tester) async {
        final controller = SuperTooltipController();
        await tester.pumpWidget(
          _app(_tooltip(controller: controller, useRootOverlay: useRootOverlay)),
        );

        expect(find.text('Tooltip content'), findsNothing);

        unawaited(controller.showTooltip());
        await tester.pumpAndSettle();
        expect(find.text('Tooltip content'), findsOneWidget);
        expect(controller.isVisible, isTrue);

        unawaited(controller.hideTooltip());
        await tester.pumpAndSettle();
        expect(find.text('Tooltip content'), findsNothing);
        expect(controller.isVisible, isFalse);
      });
    }

    testWidgets('tapping the barrier hides the tooltip', (tester) async {
      final controller = SuperTooltipController();
      await tester.pumpWidget(_app(_tooltip(controller: controller)));

      unawaited(controller.showTooltip());
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      expect(find.text('Tooltip content'), findsNothing);
      expect(controller.isVisible, isFalse);
    });

    test('controller complete/cancel are safe before any request', () {
      final controller = SuperTooltipController();
      expect(controller.complete, returnsNormally);
      expect(controller.cancel, returnsNormally);
      expect(controller.isVisible, isFalse);
    });
  });

  group('close button label', () {
    Future<Finder> showWithCloseButton(
      WidgetTester tester, {
      required bool useRootOverlay,
    }) async {
      final controller = SuperTooltipController();
      await tester.pumpWidget(
        _app(
          _tooltip(
            controller: controller,
            useRootOverlay: useRootOverlay,
            closeButtonConfig: const CloseButtonConfiguration(
              show: true,
              tooltip: 'Close',
            ),
          ),
        ),
      );
      unawaited(controller.showTooltip());
      await tester.pumpAndSettle();
      return find.byKey(SuperTooltip.insideCloseButtonKey);
    }

    for (final useRootOverlay in [false, true]) {
      group('with useRootOverlay: $useRootOverlay', () {
        testWidgets('long press does not throw', (tester) async {
          final button = await showWithCloseButton(
            tester,
            useRootOverlay: useRootOverlay,
          );

          final gesture = await tester.startGesture(tester.getCenter(button));
          await tester.pump(const Duration(seconds: 1));
          expect(tester.takeException(), isNull);

          await gesture.up();
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });

        testWidgets('mouse hover does not throw', (tester) async {
          final button = await showWithCloseButton(
            tester,
            useRootOverlay: useRootOverlay,
          );

          final mouse = await tester.createGesture(
            kind: PointerDeviceKind.mouse,
          );
          await mouse.addPointer(location: Offset.zero);
          addTearDown(mouse.removePointer);
          await mouse.moveTo(tester.getCenter(button));
          await tester.pump();
          await tester.pump(const Duration(seconds: 1));
          expect(tester.takeException(), isNull);
        });

        testWidgets('is exposed on the button to screen readers', (
          tester,
        ) async {
          final button = await showWithCloseButton(
            tester,
            useRootOverlay: useRootOverlay,
          );

          final data = tester.getSemantics(button).getSemanticsData();
          expect(data.tooltip, 'Close');
          expect(data.hasAction(SemanticsAction.tap), isTrue);
        });
      });
    }
  });

  group('gradient', () {
    testWidgets('gradient replaces the solid background color', (tester) async {
      const gradient = LinearGradient(colors: [Colors.purple, Colors.blue]);
      final controller = SuperTooltipController();
      await tester.pumpWidget(
        _app(
          _tooltip(
            controller: controller,
            style: const TooltipStyle(
              backgroundColor: Colors.red,
              gradient: gradient,
            ),
          ),
        ),
      );

      unawaited(controller.showTooltip());
      await tester.pumpAndSettle();

      final bubble = tester.widget<Container>(find.byKey(SuperTooltip.bubbleKey));
      final decoration = bubble.decoration! as ShapeDecoration;
      expect(decoration.gradient, gradient);
      expect(decoration.color, isNull);
    });

    testWidgets('backgroundColor is used without a gradient', (tester) async {
      final controller = SuperTooltipController();
      await tester.pumpWidget(
        _app(
          _tooltip(
            controller: controller,
            style: const TooltipStyle(backgroundColor: Colors.red),
          ),
        ),
      );

      unawaited(controller.showTooltip());
      await tester.pumpAndSettle();

      final bubble = tester.widget<Container>(find.byKey(SuperTooltip.bubbleKey));
      final decoration = bubble.decoration! as ShapeDecoration;
      expect(decoration.gradient, isNull);
      expect(decoration.color, Colors.red);
    });
  });

  group('positioning', () {
    testWidgets('down tooltip anchors to the bottom edge of the child',
        (tester) async {
      final controller = SuperTooltipController();
      await tester.pumpWidget(_app(_tooltip(controller: controller)));

      unawaited(controller.showTooltip());
      await tester.pumpAndSettle();

      final childRect = tester.getRect(find.byKey(_childKey));
      final bubbleRect = tester.getRect(find.byKey(SuperTooltip.bubbleKey));
      expect(bubbleRect.top, moreOrLessEquals(childRect.bottom, epsilon: 1));
    });

    testWidgets('up tooltip anchors to the top edge of the child',
        (tester) async {
      final controller = SuperTooltipController();
      await tester.pumpWidget(
        _app(_tooltip(controller: controller, direction: TooltipDirection.up)),
      );

      unawaited(controller.showTooltip());
      await tester.pumpAndSettle();

      final childRect = tester.getRect(find.byKey(_childKey));
      final bubbleRect = tester.getRect(find.byKey(SuperTooltip.bubbleKey));
      expect(bubbleRect.bottom, moreOrLessEquals(childRect.top, epsilon: 1));
    });

    testWidgets('lays out correctly inside an offset nested overlay',
        (tester) async {
      final controller = SuperTooltipController();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                const SizedBox(height: 300),
                Expanded(
                  child: Overlay(
                    initialEntries: [
                      OverlayEntry(
                        builder: (_) => Align(
                          alignment: Alignment.topCenter,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 40),
                            child: _tooltip(controller: controller),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      unawaited(controller.showTooltip());
      await tester.pumpAndSettle();

      final childRect = tester.getRect(find.byKey(_childKey));
      final bubbleRect = tester.getRect(find.byKey(SuperTooltip.bubbleKey));
      final textRect = tester.getRect(find.text('Tooltip content'));

      expect(bubbleRect.top, moreOrLessEquals(childRect.bottom, epsilon: 1));
      // With global coordinates the available height was computed as
      // negative and the content collapsed.
      expect(textRect.height, greaterThan(0));
      expect(bubbleRect.contains(textRect.center), isTrue);
    });
  });

  group('overlay mode switching', () {
    testWidgets('switching useRootOverlay while visible keeps one tooltip',
        (tester) async {
      final controller = SuperTooltipController();
      await tester.pumpWidget(
        _app(_tooltip(controller: controller, useRootOverlay: true)),
      );
      unawaited(controller.showTooltip());
      await tester.pumpAndSettle();
      expect(find.text('Tooltip content'), findsOneWidget);

      await tester.pumpWidget(
        _app(_tooltip(controller: controller, useRootOverlay: false)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Tooltip content'), findsOneWidget);

      await tester.pumpWidget(
        _app(_tooltip(controller: controller, useRootOverlay: true)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Tooltip content'), findsOneWidget);

      unawaited(controller.hideTooltip());
      await tester.pumpAndSettle();
      expect(find.text('Tooltip content'), findsNothing);
      expect(find.byKey(SuperTooltip.barrierKey), findsNothing);
    });
  });

  group('touch-through area', () {
    testWidgets('builder receives the child rect', (tester) async {
      final controller = SuperTooltipController();
      Rect? received;
      await tester.pumpWidget(
        _app(
          _tooltip(
            controller: controller,
            touchThroughAreaBuilder: (area) {
              received = area;
              return area.inflate(10);
            },
          ),
        ),
      );

      unawaited(controller.showTooltip());
      await tester.pumpAndSettle();

      final childRect = tester.getRect(find.byKey(_childKey));
      expect(received, childRect);
      expect(_barrierShape(tester).clipRect, childRect.inflate(10));
    });

    testWidgets('deprecated touchThroughArea is still honored',
        (tester) async {
      final controller = SuperTooltipController();
      const area = Rect.fromLTWH(10, 10, 50, 50);
      await tester.pumpWidget(
        _app(_tooltip(controller: controller, touchThroughArea: area)),
      );

      unawaited(controller.showTooltip());
      await tester.pumpAndSettle();

      expect(_barrierShape(tester).clipRect, area);
    });
  });

  test('deprecated verticalOffset still compiles and is preserved', () {
    // ignore: deprecated_member_use_from_same_package
    const config = PositionConfiguration(verticalOffset: 5);
    // ignore: deprecated_member_use_from_same_package
    expect(config.copyWith().verticalOffset, 5);
  });
}
