import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tilt/flutter_tilt.dart';
import 'package:flutter_tilt/src/internal/tilt_state.dart';

import 'container_gesture_direction_cases.dart';

/// 测试容器构造函数
///
/// [onGestureMove] / [onGestureLeave] 为手势回调，未传入时保持容器默认值
typedef TiltGestureWidgetBuilder = Widget Function({
  void Function(TiltDataModel, GesturesType)? onGestureMove,
  void Function(TiltDataModel, GesturesType)? onGestureLeave,
});

/// Touch 手势等待时间
///
/// 测试容器默认 fps=60（帧间隔约 16ms），
/// 等待 20ms 以确保区域外的下一次 move 不会被丢弃
const tiltFpsThrottleWait = Duration(milliseconds: 20);

/// 计算测试预期的倾斜数据
TiltState tiltDataTestCalculate(
  Offset areaProgress,
  GesturesType gesturesType,
) =>
    TiltState(
      isInit: true,
      width: 10,
      height: 10,
      areaProgress: areaProgress,
      tiltConfig: const TiltConfig(),
      isActive: true,
      currentGesturesType: gesturesType,
    );

/// 注册 Touch 手势通用测试
///
/// [buildWidget] 构造被测容器，
/// [childFinder] 与 [childCount] 用于断言子节点数量
void runTiltContainerTouchTests({
  required TiltGestureWidgetBuilder buildWidget,
  required Finder childFinder,
  required int childCount,
}) {
  final tiltScaffoldFinder = find.byKey(const Key('tilt_scaffold'));
  final tiltWidgetFinder = find.byKey(const Key('tilt_widget'));

  testWidgets('gestures move leave', (WidgetTester tester) async {
    TiltDataModel? moveTiltDataTest;
    TiltDataModel? leaveTiltDataTest;
    GesturesType? moveGesturesTypeTest;
    GesturesType? leaveGesturesTypeTest;
    final leaveTiltDataTestExpect =
        tiltDataTestCalculate(Offset.zero, GesturesType.touch).toModel();

    /// 回调赋值
    await tester.pumpWidget(
      buildWidget(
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
    expect(childFinder, findsNWidgets(childCount));
    expect(moveGesturesTypeTest, GesturesType.touch);
    expect(moveTiltDataTest != null, true);

    /// 倾斜 touch leave
    await tester.fling(tiltScaffoldFinder, const Offset(0.0, -1.0), 0.1);
    expect(childFinder, findsNWidgets(childCount));
    expect(leaveGesturesTypeTest, GesturesType.touch);
    expect(leaveTiltDataTest, leaveTiltDataTestExpect);
  });

  testWidgets('onPointerCancel before movement', (WidgetTester tester) async {
    TiltDataModel? movedData;
    await tester.pumpWidget(
      buildWidget(onGestureMove: (data, _) => movedData = data),
    );
    await tester.pumpAndSettle();

    final pointer = TestPointer();
    final location = tester.getCenter(tiltWidgetFinder);
    await tester.sendEventToBinding(pointer.down(location));
    await tester.sendEventToBinding(pointer.cancel());
    await tester.pumpAndSettle();
    expect(childFinder, findsNWidgets(childCount));
    expect(movedData, isNull);
    await tester.sendEventToBinding(pointer.removePointer());

    final nextGesture = await tester.startGesture(location);
    await nextGesture.moveTo(location + const Offset(2, 0));
    await tester.pumpAndSettle();
    expect(
      movedData,
      tiltDataTestCalculate(const Offset(-0.4, 0), GesturesType.touch)
          .toModel(),
    );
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
      buildWidget(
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
    expect(
      movedData,
      tiltDataTestCalculate(const Offset(-0.4, 0), GesturesType.touch)
          .toModel(),
    );
    expect(leaveCount, 0);

    await tester.sendEventToBinding(pointer.cancel());
    await tester.pumpAndSettle();
    expect(leaveCount, 1);
    expect(leftType, GesturesType.touch);
    expect(
      leftData,
      tiltDataTestCalculate(Offset.zero, GesturesType.touch).toModel(),
    );
    expect(childFinder, findsNWidgets(childCount));
    await tester.sendEventToBinding(pointer.removePointer());
  });

  /// 测试 Touch 用例
  for (final ContainerGestureDirectionCase(:name, :inside, :outside, :progress)
      in containerTouchDirectionCases) {
    testWidgets('move $name', (WidgetTester tester) async {
      TiltDataModel? movedData;
      GesturesType? movedType;
      final expected =
          tiltDataTestCalculate(progress, GesturesType.touch).toModel();
      await tester.pumpWidget(
        buildWidget(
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
      await tester.pump(tiltFpsThrottleWait);
      await gesture.moveTo(center + outside);
      await tester.pump();
      expect(childFinder, findsNWidgets(childCount));
      expect(movedType, GesturesType.touch);
      expect(movedData, expected, reason: 'outside the area');
      await gesture.up();
      await tester.pumpAndSettle();
    });
  }
}
