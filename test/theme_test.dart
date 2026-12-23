import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:super_tooltip/super_tooltip.dart';

void main() {
  for (final useRootOverlay in [false, true]) {
    testWidgets(
        'uses the material_ui theme of the app '
        'with useRootOverlay: $useRootOverlay', (tester) async {
      const cardColor = Color(0xFF123456);
      final controller = SuperTooltipController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(cardColor: cardColor),
          home: Center(
            child: SuperTooltip(
              controller: controller,
              useRootOverlay: useRootOverlay,
              content: const SizedBox(height: 40, width: 100),
              child: const SizedBox(height: 20, width: 20),
            ),
          ),
        ),
      );
      unawaited(controller.showTooltip());
      await tester.pumpAndSettle();

      final bubble = tester.widget<Container>(
        find.byKey(SuperTooltip.bubbleKey),
      );
      expect((bubble.decoration! as ShapeDecoration).color, cardColor);
    });
  }
}
