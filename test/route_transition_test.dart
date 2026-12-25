import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:super_tooltip/super_tooltip.dart';

/// Shows its tooltip from a post-frame callback, so while the enclosing route
/// is still animating in.
class _AutoShow extends StatefulWidget {
  const _AutoShow({
    required this.controller,
    required this.direction,
    required this.useRootOverlay,
  });

  final SuperTooltipController controller;
  final TooltipDirection direction;
  final bool useRootOverlay;

  @override
  State<_AutoShow> createState() => _AutoShowState();
}

class _AutoShowState extends State<_AutoShow> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.controller.showTooltip();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 250,
      width: double.infinity,
      child: Align(
        alignment: Alignment.topCenter,
        child: SuperTooltip(
          controller: widget.controller,
          useRootOverlay: widget.useRootOverlay,
          positionConfig: PositionConfiguration(
            preferredDirection: widget.direction,
          ),
          content: const SizedBox(height: 60, width: 100),
          child: const SizedBox(height: 40, width: 100),
        ),
      ),
    );
  }
}

void main() {
  late SuperTooltipController controller;

  setUp(() => controller = SuperTooltipController());
  tearDown(() => controller.dispose());

  final bubble = find.byKey(SuperTooltip.bubbleKey);

  Future<void> openSheet(
    WidgetTester tester, {
    required bool useRootOverlay,
    TooltipDirection direction = TooltipDirection.down,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              builder: (_) => _AutoShow(
                controller: controller,
                direction: direction,
                useRootOverlay: useRootOverlay,
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump();
  }

  for (final useRootOverlay in [false, true]) {
    group('useRootOverlay: $useRootOverlay', () {
      for (final direction in TooltipDirection.values) {
        testWidgets(
          '$direction tooltip shown while a sheet opens is laid out as '
          'if shown after it opened',
          (tester) async {
            await openSheet(
              tester,
              useRootOverlay: useRootOverlay,
              direction: direction,
            );
            await tester.pumpAndSettle();
            final whileOpening = tester.getRect(bubble);

            unawaited(controller.hideTooltip());
            await tester.pumpAndSettle();
            expect(bubble, findsNothing);
            unawaited(controller.showTooltip());
            await tester.pumpAndSettle();

            expect(whileOpening, tester.getRect(bubble));
            expect(whileOpening.height, greaterThan(60));
          },
        );
      }

      testWidgets('waits for the sheet to open before showing', (tester) async {
        await openSheet(tester, useRootOverlay: useRootOverlay);
        await tester.pump(const Duration(milliseconds: 50));
        expect(bubble, findsNothing);
        expect(controller.isVisible, isFalse);

        await tester.pumpAndSettle();
        expect(bubble, findsOneWidget);
        expect(controller.isVisible, isTrue);
      });

      testWidgets('hiding while the sheet opens cancels the tooltip', (
        tester,
      ) async {
        await openSheet(tester, useRootOverlay: useRootOverlay);
        await tester.pump(const Duration(milliseconds: 50));
        unawaited(controller.hideTooltip());

        await tester.pumpAndSettle();
        expect(bubble, findsNothing);
        expect(controller.isVisible, isFalse);
      });

      testWidgets('closing the sheet while it opens is safe', (tester) async {
        await openSheet(tester, useRootOverlay: useRootOverlay);
        await tester.pump(const Duration(milliseconds: 50));
        var released = false;
        unawaited(controller.showTooltip().whenComplete(() => released = true));
        tester.state<NavigatorState>(find.byType(Navigator)).pop();

        await tester.pumpAndSettle();
        expect(bubble, findsNothing);
        expect(tester.takeException(), isNull);
        expect(released, isTrue);
        expect(controller.isVisible, isFalse);
      });

      testWidgets('shows immediately when no route is animating', (
        tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Center(
              child: SuperTooltip(
                controller: controller,
                useRootOverlay: useRootOverlay,
                content: const SizedBox(height: 60, width: 100),
                child: const SizedBox(height: 40, width: 100),
              ),
            ),
          ),
        );
        unawaited(controller.showTooltip());
        await tester.pump();
        expect(bubble, findsOneWidget);
        await tester.pumpAndSettle();
      });
    });
  }
}
