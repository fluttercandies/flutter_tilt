import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tilt/flutter_tilt.dart';
import 'package:flutter_tilt/src/internal/tilt_state.dart';
import '../../shared_widgets/container_gesture_direction_cases.dart';
import '../../shared_widgets/tilt_projector_container_widget.dart';

void main() {
  group('TiltProjectorContainer :: tilt gestures hover ::', () {
    const tiltConfig = TiltConfig();
    TiltState tiltDataTestCalculate(Offset areaProgress) => TiltState(
          isInit: true,
          width: 10,
          height: 10,
          areaProgress: areaProgress,
          tiltConfig: tiltConfig,
          isActive: true,
          currentGesturesType: GesturesType.hover,
        );

    final tiltWidgetFinder = find.byKey(const Key('tilt_widget'));
    final childFinder = find.text('Tilt');
    final testPointer = TestPointer(1, PointerDeviceKind.mouse);
    final leaveTiltDataExpect = tiltDataTestCalculate(Offset.zero).toModel();

    testWidgets('gestures move leave', (WidgetTester tester) async {
      TiltDataModel? moveTiltDataTest;
      TiltDataModel? leaveTiltDataTest;
      GesturesType? moveGesturesTypeTest;
      GesturesType? leaveGesturesTypeTest;

      /// 回调赋值
      await tester.pumpWidget(
        TiltProjectorContainerWidget(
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

      /// mouse hover
      final hoverEventLocation = tester.getCenter(tiltWidgetFinder);

      /// 倾斜 hover move
      await tester.sendEventToBinding(testPointer.hover(hoverEventLocation));
      await tester.pumpAndSettle();
      expect(childFinder, findsNWidgets(2));
      expect(moveGesturesTypeTest, GesturesType.hover);
      expect(moveTiltDataTest != null, true);

      /// 倾斜 hover leave
      await tester.sendEventToBinding(testPointer.hover(const Offset(-1, -1)));
      await tester.pumpAndSettle();
      expect(childFinder, findsNWidgets(2));
      expect(leaveGesturesTypeTest, GesturesType.hover);
      expect(leaveTiltDataTest, leaveTiltDataExpect);

      await tester.sendEventToBinding(testPointer.removePointer());
    });

    /// 测试 Hover 用例
    for (final ContainerGestureDirectionCase(
          :name,
          :inside,
          :outside,
          :progress
        ) in containerHoverDirectionCases) {
      testWidgets('move $name', (WidgetTester tester) async {
        TiltDataModel? movedData;
        TiltDataModel? leftData;
        GesturesType? movedType;
        GesturesType? leftType;
        await tester.pumpWidget(
          TiltProjectorContainerWidget(
            onGestureMove: (data, type) {
              movedData = data;
              movedType = type;
            },
            onGestureLeave: (data, type) {
              leftData = data;
              leftType = type;
            },
          ),
        );
        // Hover 在区域内位置时，应产生对应的倾斜数据，且不触发离开回调
        final pointer = TestPointer(1, PointerDeviceKind.mouse);
        final center = tester.getCenter(tiltWidgetFinder);
        await tester.sendEventToBinding(pointer.hover(center + inside));
        await tester.pumpAndSettle();
        expect(childFinder, findsNWidgets(2));
        expect(movedType, GesturesType.hover);
        expect(movedData, tiltDataTestCalculate(progress).toModel());
        expect(leftData, isNull);

        // 移至区域外时，应触发离开回调并返回预期的复原数据
        await tester.sendEventToBinding(pointer.hover(center + outside));
        await tester.pumpAndSettle();
        expect(childFinder, findsNWidgets(2));
        expect(leftType, GesturesType.hover);
        expect(leftData, leaveTiltDataExpect);
        await tester.sendEventToBinding(pointer.removePointer());
      });
    }
  });
}
