import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tilt/flutter_tilt.dart';
import 'package:flutter_tilt/src/widgets/containers/tilt_parallax_container.dart';

import '../../shared_widgets/tilt_parallax_container_widget.dart';

void main() {
  group('TiltParallaxContainer ::', () {
    testWidgets('reverse parallax retains the rendered layer positions',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const TiltParallaxContainerWidget(
          tiltConfig: TiltConfig(initial: Offset(1, 0), enableReverse: true),
        ),
      );
      await tester.pumpAndSettle();

      for (final label in ['outer', 'inner', 'behind']) {
        final center = tester.getCenter(find.text(label));
        expect(center.dx, closeTo(5.938664654836236, 1e-6), reason: label);
        expect(center.dy, closeTo(15, 1e-6), reason: label);
      }
    });

    for (final enableReverse in [false, true]) {
      testWidgets('translates each layer with enableReverse $enableReverse',
          (WidgetTester tester) async {
        await tester.pumpWidget(
          TiltParallaxContainerWidget(
            tiltConfig: TiltConfig(
              initial: const Offset(1, 0.5),
              enableReverse: enableReverse,
            ),
          ),
        );
        await tester.pumpAndSettle();

        for (final label in ['outer', 'inner', 'behind']) {
          final layer = find.ancestor(
            of: find.text(label),
            matching: find.byType(TiltParallaxContainer),
          );
          final transform = tester.widget<Transform>(
            find.descendant(of: layer, matching: find.byType(Transform)),
          );
          expect(
            transform.transform.entry(0, 3),
            closeTo(enableReverse ? -10 : 10, 1e-9),
            reason: '$label horizontal translation',
          );
          expect(
            transform.transform.entry(1, 3),
            closeTo(enableReverse ? -5 : 5, 1e-9),
            reason: '$label vertical translation',
          );
        }
      });
    }
  });
}
