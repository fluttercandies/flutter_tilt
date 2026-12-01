import 'package:flutter/gestures.dart';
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

/// 注册 Hover 手势通用测试（移动离开、方向用例）
///
/// [buildWidget] 构造被测容器，
/// [childFinder] 与 [childCount] 用于断言子节点数量
void runTiltContainerHoverTests({
  required TiltGestureWidgetBuilder buildWidget,
  required Finder childFinder,
  required int childCount,
}) {
  final tiltWidgetFinder = find.byKey(const Key('tilt_widget'));

  testWidgets('gestures move leave', (WidgetTester tester) async {
    TiltDataModel? moveTiltDataTest;
    TiltDataModel? leaveTiltDataTest;
    GesturesType? moveGesturesTypeTest;
    GesturesType? leaveGesturesTypeTest;
    final leaveTiltDataExpect =
        tiltDataTestCalculate(Offset.zero, GesturesType.hover).toModel();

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

    /// mouse hover
    final hoverEventLocation = tester.getCenter(tiltWidgetFinder);
    final testPointer = TestPointer(1, PointerDeviceKind.mouse);

    /// 倾斜 hover move
    await tester.sendEventToBinding(testPointer.hover(hoverEventLocation));
    await tester.pumpAndSettle();
    expect(childFinder, findsNWidgets(childCount));
    expect(moveGesturesTypeTest, GesturesType.hover);
    expect(moveTiltDataTest != null, true);

    /// 倾斜 hover leave
    await tester.sendEventToBinding(testPointer.hover(const Offset(-1, -1)));
    await tester.pumpAndSettle();
    expect(childFinder, findsNWidgets(childCount));
    expect(leaveGesturesTypeTest, GesturesType.hover);
    expect(leaveTiltDataTest, leaveTiltDataExpect);

    await tester.sendEventToBinding(testPointer.removePointer());
  });

  /// 测试 Hover 用例
  for (final ContainerGestureDirectionCase(:name, :inside, :outside, :progress)
      in containerHoverDirectionCases) {
    testWidgets('move $name', (WidgetTester tester) async {
      TiltDataModel? movedData;
      TiltDataModel? leftData;
      GesturesType? movedType;
      GesturesType? leftType;
      await tester.pumpWidget(
        buildWidget(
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

      /// Hover 在区域内位置时，应产生对应的倾斜数据，且不触发离开回调
      final pointer = TestPointer(1, PointerDeviceKind.mouse);
      final center = tester.getCenter(tiltWidgetFinder);
      await tester.sendEventToBinding(pointer.hover(center + inside));
      await tester.pumpAndSettle();
      expect(childFinder, findsNWidgets(childCount));
      expect(movedType, GesturesType.hover);
      expect(
        movedData,
        tiltDataTestCalculate(progress, GesturesType.hover).toModel(),
      );
      expect(leftData, isNull);

      /// 移至区域外时，应触发离开回调并返回预期的复原数据
      await tester.sendEventToBinding(pointer.hover(center + outside));
      await tester.pumpAndSettle();
      expect(childFinder, findsNWidgets(childCount));
      expect(leftType, GesturesType.hover);
      expect(
        leftData,
        tiltDataTestCalculate(Offset.zero, GesturesType.hover).toModel(),
      );
      await tester.sendEventToBinding(pointer.removePointer());
    });
  }
}
