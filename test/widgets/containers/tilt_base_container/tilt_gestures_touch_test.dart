import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tilt/flutter_tilt.dart';
import 'package:flutter_tilt/src/internal/tilt_state.dart';
import '../../shared_widgets/container_gesture_direction_cases.dart';
import '../../shared_widgets/tilt_base_container_widget.dart';

void main() {
  group('TiltBaseContainer :: tilt gestures touch ::', () {
    const tiltConfig = TiltConfig();
    TiltState tiltDataTestCalculate(Offset areaProgress) => TiltState(
          isInit: true,
          width: 10,
          height: 10,
          areaProgress: areaProgress,
          tiltConfig: tiltConfig,
          isActive: true,
          currentGesturesType: GesturesType.touch,
        );

    final tiltScaffoldFinder = find.byKey(const Key('tilt_scaffold'));
    final tiltWidgetFinder = find.byKey(const Key('tilt_widget'));
    final childFinder = find.text('Tilt');

    testWidgets('gestures move leave', (WidgetTester tester) async {
      TiltDataModel? moveTiltDataTest;
      TiltDataModel? leaveTiltDataTest;
      GesturesType? moveGesturesTypeTest;
      GesturesType? leaveGesturesTypeTest;
      final leaveTiltDataTestExpect =
          tiltDataTestCalculate(Offset.zero).toModel();

      /// 回调赋值
      await tester.pumpWidget(
        TiltBaseContainerWidget(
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

      /// 倾斜 touch move
      await tester.fling(tiltWidgetFinder, const Offset(0.0, 5.0), 0.1);
      expect(childFinder, findsOneWidget);
      expect(moveGesturesTypeTest, GesturesType.touch);
      expect(moveTiltDataTest != null, true);

      /// 倾斜 touch leave
      await tester.fling(tiltScaffoldFinder, const Offset(0.0, -1.0), 0.1);
      expect(childFinder, findsOneWidget);
      expect(leaveGesturesTypeTest, GesturesType.touch);
      expect(leaveTiltDataTest, leaveTiltDataTestExpect);
    });
    testWidgets('onPointerCancel before movement', (WidgetTester tester) async {
      TiltDataModel? movedData;
      await tester.pumpWidget(
        TiltBaseContainerWidget(onGestureMove: (data, _) => movedData = data),
      );
      await tester.pumpAndSettle();

      final pointer = TestPointer();
      final location = tester.getCenter(tiltWidgetFinder);
      await tester.sendEventToBinding(pointer.down(location));
      await tester.sendEventToBinding(pointer.cancel());
      await tester.pumpAndSettle();
      expect(childFinder, findsOneWidget);
      expect(movedData, isNull);
      await tester.sendEventToBinding(pointer.removePointer());

      final nextGesture = await tester.startGesture(location);
      await nextGesture.moveTo(location + const Offset(2, 0));
      await tester.pumpAndSettle();
      expect(movedData, tiltDataTestCalculate(const Offset(-0.4, 0)).toModel());
      await nextGesture.up();
      await tester.pumpAndSettle();
    });
    testWidgets('onPointerCancel after active movement',
        (WidgetTester tester) async {
      TiltDataModel? movedData;
      TiltDataModel? leftData;
      GesturesType? movedType;
      GesturesType? leftType;
      var leaveCount = 0;
      await tester.pumpWidget(
        TiltBaseContainerWidget(
          onGestureMove: (data, type) {
            movedData = data;
            movedType = type;
          },
          onGestureLeave: (data, type) {
            leftData = data;
            leftType = type;
            leaveCount++;
          },
        ),
      );
      await tester.pumpAndSettle();

      final pointer = TestPointer();
      final location = tester.getCenter(tiltWidgetFinder);
      await tester.sendEventToBinding(pointer.down(location));
      await tester
          .sendEventToBinding(pointer.move(location + const Offset(2, 0)));
      await tester.pump();
      expect(movedType, GesturesType.touch);
      expect(movedData, tiltDataTestCalculate(const Offset(-0.4, 0)).toModel());
      expect(leaveCount, 0);

      await tester.sendEventToBinding(pointer.cancel());
      await tester.pumpAndSettle();
      expect(leaveCount, 1);
      expect(leftType, GesturesType.touch);
      expect(leftData, tiltDataTestCalculate(Offset.zero).toModel());
      expect(childFinder, findsOneWidget);
      await tester.sendEventToBinding(pointer.removePointer());
    });

    /// 测试 Touch 用例
    for (final ContainerGestureDirectionCase(
          :name,
          :inside,
          :outside,
          :progress
        ) in containerTouchDirectionCases) {
      testWidgets('move $name', (WidgetTester tester) async {
        TiltDataModel? movedData;
        GesturesType? movedType;
        final expected = tiltDataTestCalculate(progress).toModel();
        await tester.pumpWidget(
          TiltBaseContainerWidget(
            onGestureMove: (data, type) {
              movedData = data;
              movedType = type;
            },
          ),
        );
        await tester.pumpAndSettle();

        /// 从中心拖至区域内位置，验证该方向的倾斜数据
        final center = tester.getCenter(tiltWidgetFinder);
        final gesture = await tester.startGesture(center);
        await gesture.moveTo(center + inside);
        await tester.pump();
        expect(movedType, GesturesType.touch);
        expect(movedData, expected, reason: 'inside the area');

        // 清空上次结果并等待结束，验证区域外移动产生新的边界限制回调
        movedData = null;
        movedType = null;
        await tester.pump(const Duration(milliseconds: 20));
        await gesture.moveTo(center + outside);
        await tester.pump();
        expect(childFinder, findsOneWidget);
        expect(movedType, GesturesType.touch);
        expect(movedData, expected, reason: 'outside the area');
        await gesture.up();
        await tester.pumpAndSettle();
      });
    }

    testWidgets('ShadowConfig.disable = true', (WidgetTester tester) async {
      TiltDataModel? moveTiltDataTest;
      TiltDataModel? leaveTiltDataTest;
      GesturesType? moveGesturesTypeTest;
      GesturesType? leaveGesturesTypeTest;
      final leaveTiltDataTestExpect =
          tiltDataTestCalculate(Offset.zero).toModel();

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
