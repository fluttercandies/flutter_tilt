import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tilt/flutter_tilt.dart';

import '../../shared_widgets/tilt_projector_container_widget.dart';
import '../test_utils/tilt_gestures_touch_test_utils.dart';

void main() {
  group('TiltProjectorContainer :: tilt gestures touch ::', () {
    final childFinder = find.text('Tilt');
    final tiltWidgetFinder = find.byKey(const Key('tilt_widget'));
    final tiltScaffoldFinder = find.byKey(const Key('tilt_scaffold'));

    /// 投影阴影的模糊效果（禁用后 TiltShadowProjector 不再构建）
    final projectorShadowFinder = find.descendant(
      of: find.byType(TiltShadowProjector),
      matching: find.byType(ImageFiltered),
    );

    /// Touch 手势通用测试
    runTiltContainerTouchTests(
      buildWidget: ({onGestureMove, onGestureLeave}) =>
          TiltProjectorContainerWidget(
        onGestureMove: onGestureMove,
        onGestureLeave: onGestureLeave,
      ),
      childFinder: childFinder,
      childCount: 2,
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

      await tester.pumpWidget(const TiltProjectorContainerWidget());
      await tester.pumpAndSettle();
      expect(projectorShadowFinder, findsOneWidget);

      /// 回调赋值
      await tester.pumpWidget(
        TiltProjectorContainerWidget(
          shadowConfig: const ShadowProjectorConfig(disable: true),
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
      expect(projectorShadowFinder, findsNothing);

      /// 倾斜 touch move
      await tester.fling(tiltWidgetFinder, const Offset(0.0, 5.0), 0.1);
      expect(childFinder, findsNWidgets(1));
      expect(moveGesturesTypeTest, GesturesType.touch);
      expect(moveTiltDataTest != null, true);
      expect(projectorShadowFinder, findsNothing);

      /// 倾斜 touch leave
      await tester.fling(tiltScaffoldFinder, const Offset(0.0, -1.0), 0.1);
      expect(childFinder, findsNWidgets(1));
      expect(leaveGesturesTypeTest, GesturesType.touch);
      expect(leaveTiltDataTest, leaveTiltDataTestExpect);
    });
  });
}
