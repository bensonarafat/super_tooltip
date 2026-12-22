import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:super_tooltip/super_tooltip.dart';

const _target = Key('target');

void main() {
  final bubble = find.byKey(SuperTooltip.bubbleKey);
  final barrier = find.byKey(SuperTooltip.barrierKey);

  Widget tooltip({
    SuperTooltipController? controller,
    AnimationConfiguration animationConfig = const AnimationConfiguration(),
  }) {
    // Not const, so that every rebuild of the parent updates the tooltip.
    return Center(
      child: SuperTooltip(
        controller: controller,
        animationConfig: animationConfig,
        content: const SizedBox(height: 60, width: 100),
        child: const ColoredBox(
          key: _target,
          color: Colors.blue,
          child: SizedBox(height: 40, width: 100),
        ),
      ),
    );
  }

  Widget app({
    SuperTooltipController? controller,
    AnimationConfiguration animationConfig = const AnimationConfiguration(),
  }) {
    return MaterialApp(
      home: tooltip(controller: controller, animationConfig: animationConfig),
    );
  }

  Future<void> open(WidgetTester tester) async {
    await tester.tap(find.byKey(_target));
    await tester.pumpAndSettle();
    expect(bubble, findsOneWidget);
  }

  Future<void> tapOutside(WidgetTester tester) async {
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
  }

  testWidgets('tapping outside closes the tooltip after a rebuild', (
    tester,
  ) async {
    await tester.pumpWidget(app());
    await open(tester);

    await tester.pumpWidget(app());
    await tapOutside(tester);

    expect(tester.takeException(), isNull);
    expect(bubble, findsNothing);
    expect(barrier, findsNothing);

    await open(tester);
  });

  testWidgets('tapping outside closes the tooltip after the app was in the '
      'background and the platform brightness toggled', (tester) async {
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            MediaQuery.platformBrightnessOf(context);
            return tooltip();
          },
        ),
      ),
    );
    await open(tester);

    // iOS renders app switcher snapshots in both brightnesses.
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    for (final state in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    await tapOutside(tester);

    expect(tester.takeException(), isNull);
    expect(bubble, findsNothing);
    expect(barrier, findsNothing);
  });

  testWidgets('showDuration still closes the tooltip after a rebuild', (
    tester,
  ) async {
    const config = AnimationConfiguration(showDuration: Duration(seconds: 2));
    await tester.pumpWidget(app(animationConfig: config));
    await open(tester);

    await tester.pumpWidget(app(animationConfig: config));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(bubble, findsNothing);
  });

  testWidgets('tapping outside closes the tooltip after its controller was '
      'replaced', (tester) async {
    final first = SuperTooltipController();
    final second = SuperTooltipController();
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    await tester.pumpWidget(app(controller: first));
    await open(tester);

    await tester.pumpWidget(app(controller: second));
    await tapOutside(tester);

    expect(tester.takeException(), isNull);
    expect(bubble, findsNothing);
  });

  testWidgets('can switch between an internal and an external controller', (
    tester,
  ) async {
    final external = SuperTooltipController();
    addTearDown(external.dispose);

    await tester.pumpWidget(app());
    await tester.pumpWidget(app(controller: external));
    await open(tester);
    expect(external.isVisible, isTrue);
    await tapOutside(tester);
    expect(bubble, findsNothing);

    await tester.pumpWidget(app());
    await open(tester);
    expect(external.isVisible, isFalse);
    await tapOutside(tester);
    expect(bubble, findsNothing);
  });
}
