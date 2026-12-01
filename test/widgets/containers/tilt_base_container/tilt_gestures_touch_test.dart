import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tilt/flutter_tilt.dart';

import '../../shared_widgets/tilt_base_container_widget.dart';
import '../test_utils/tilt_gestures_touch_test_utils.dart';

void main() {
  group('TiltBaseContainer :: tilt gestures touch ::', () {
    final childFinder = find.text('Tilt');
    final tiltWidgetFinder = find.byKey(const Key('tilt_widget'));
    final tiltScaffoldFinder = find.byKey(const Key('tilt_scaffold'));

    /// Touch 手势通用测试
    runTiltContainerTouchTests(
      buildWidget: ({onGestureMove, onGestureLeave}) => TiltBaseContainerWidget(
        onGestureMove: onGestureMove,
        onGestureLeave: onGestureLeave,
      ),
      childFinder: childFinder,
      childCount: 1,
    );

    testWidgets('ShadowConfig.disable = true', (WidgetTester tester) async {
      TiltDataModel? moveTiltDataTest;
      TiltDataModel? leaveTiltDataTest;
      GesturesType? moveGesturesTypeTest;
      GesturesType? leaveGesturesTypeTest;
      final leaveTiltDataTestExpect = tiltDataTestCalculate(
        Offset.zero,
        GesturesType.touch,
      ).toModel();

      BoxDecoration shadowDecoration() {
        final shadow = find.byType(TiltShadowBase);
        final container = tester.widget<Container>(
          find.descendant(of: shadow, matching: find.byType(Container)).first,
        );
        return container.decoration! as BoxDecoration;
      }

      await tester.pumpWidget(const TiltBaseContainerWidget());
      await tester.pumpAndSettle();
      expect(shadowDecoration().boxShadow, isNotEmpty);

      await tester.pumpWidget(
        TiltBaseContainerWidget(
          shadowConfig: const ShadowBaseConfig(disable: true),
          onGestureMove: (TiltDataModel tiltData, GesturesType gesturesType) {
            moveTiltDataTest = tiltData;
            moveGesturesTypeTest = gesturesType;
          },
          onGestureLeave: (TiltDataModel tiltData, GesturesType gesturesType) {
            leaveTiltDataTest = tiltData;
            leaveGesturesTypeTest = gesturesType;
          },
        ),
      );
      await tester.pumpAndSettle();
      expect(shadowDecoration().boxShadow, isNull);

      /// 倾斜 touch move
      await tester.fling(tiltWidgetFinder, const Offset(0.0, 5.0), 0.1);
      expect(childFinder, findsNWidgets(1));
      expect(moveGesturesTypeTest, GesturesType.touch);
      expect(moveTiltDataTest != null, true);
      expect(shadowDecoration().boxShadow, isNull);

      /// 倾斜 touch leave
      await tester.fling(tiltScaffoldFinder, const Offset(0.0, -1.0), 0.1);
      expect(childFinder, findsNWidgets(1));
      expect(leaveGesturesTypeTest, GesturesType.touch);
      expect(leaveTiltDataTest, leaveTiltDataTestExpect);
    });
  });
}
