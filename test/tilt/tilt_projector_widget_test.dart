import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tilt/flutter_tilt.dart';

import '../shared_widgets/test_wrapper.dart';
import 'shared_widgets/tilt_widget.dart';

void main() {
  final childFinder = find.text('Tilt');

  group('Tilt.projector ::', () {
    testWidgets('default', (WidgetTester tester) async {
      await tester.pumpWidget(const TiltProjectorWidget());
      await tester.pumpAndSettle();
      expect(childFinder, findsNWidgets(2));
      expect(find.byType(TiltLight), findsNothing);
    });

    testWidgets('enabled projector light', (WidgetTester tester) async {
      await tester.pumpWidget(
        const TiltProjectorWidget(
          lightConfig: LightProjectorConfig(disable: false),
        ),
      );
      await tester.pumpAndSettle();
      expect(childFinder, findsNWidgets(2));
      final lightFinder = find.byType(TiltLight);
      expect(lightFinder, findsOneWidget);
      expect(tester.widget<TiltLight>(lightFinder).lightConfig.disable, false);
      final lightDecoration = tester.widget<DecoratedBox>(
        find.descendant(of: lightFinder, matching: find.byType(DecoratedBox)),
      );
      expect(
        (lightDecoration.decoration as BoxDecoration).gradient,
        isA<RadialGradient>(),
      );
    });

    testWidgets('ChildLayout UI layer order', (WidgetTester tester) async {
      const outerKey = Key('outer');
      const innerKey = Key('inner');
      const childKey = Key('child');
      const behindKey = Key('behind');
      const layerOrder = [outerKey, innerKey, childKey, behindKey];

      Widget buildTestWidget() {
        return const TiltProjectorWidget(
          childLayout: ChildLayout(
            outer: [Text('outer', key: outerKey)],
            inner: [Text('inner', key: innerKey)],
            behind: [Text('behind', key: behindKey)],
          ),
        );
      }

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();
      final allTextKeys = tester
          .widgetList<Text>(find.byType(Text))
          .map((value) => value.key)
          .toList()
          .reversed;
      expect(allTextKeys, [
        ...layerOrder,

        /// 投影层
        ...layerOrder,
      ]);
    });

    testWidgets('child rebuild count', (WidgetTester tester) async {
      const fps = 120;
      var moveCount = 0;
      var childBuildCount = 0;

      await tester.pumpWidget(
        TestWrapper(
          child: Tilt.projector(
            key: const Key('tilt_widget'),
            fps: fps,
            onGestureMove: (_, __) {
              moveCount++;
            },
            child: Builder(
              builder: (_) {
                childBuildCount++;
                return const SizedBox(
                  width: 10,
                  height: 10,
                  child: Text('Tilt'),
                );
              },
            ),
          ),
        ),
      );

      await tester.timedDrag(
        find.byKey(const Key('tilt_widget')),
        const Offset(0.0, 5.0),
        const Duration(milliseconds: 1000),
        frequency: fps.toDouble(),
      );
      await tester.pumpAndSettle();

      expect(moveCount, fps + 1);
      expect(childBuildCount, 2);
    });
  });
}
