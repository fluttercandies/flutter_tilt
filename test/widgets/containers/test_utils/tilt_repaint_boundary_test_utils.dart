import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tilt/flutter_tilt.dart';

import '../../../shared_widgets/test_wrapper.dart';
import '../../shared_widgets/paint_counter.dart';

/// 注册 RepaintBoundary 通用测试
///
/// [buildTilt] 构造被测的 Tilt 组件，
/// [innerPaintCounter] 为边界内的 PaintCounter，需作为 Tilt 的 child 传入
void runTiltContainerRepaintBoundaryTests({
  required String containerName,
  required Widget Function(
    TiltController tiltController,
    Widget innerPaintCounter,
  ) buildTilt,
}) {
  group('$containerName :: RepaintBoundary ::', () {
    testWidgets(
      'does not repaint the parent subtree while the tilt animates',
      (WidgetTester tester) async {
        var outerPaintCount = 0;
        var innerPaintCount = 0;
        final tiltController = TiltController();

        await tester.pumpWidget(
          TestWrapper(
            child: RepaintBoundary(
              child: PaintCounter(
                /// 边界 *外* 的计数器（位于 Tilt 之上）。
                onPaint: () => outerPaintCount++,
                child: Center(
                  child: SizedBox(
                    width: 50,
                    height: 50,
                    child: buildTilt(
                      tiltController,
                      PaintCounter(
                        /// 边界 *内* 的计数器（位于倾斜 Transform 之下）。
                        onPaint: () => innerPaintCount++,
                        child: const SizedBox(width: 50, height: 50),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final outerPaintCountBeforeAnimation = outerPaintCount;
        final innerPaintCountBeforeAnimation = innerPaintCount;
        expect(outerPaintCountBeforeAnimation, greaterThan(0));
        expect(innerPaintCountBeforeAnimation, greaterThan(0));

        /// 触发倾斜动画
        tiltController.move(
          position: const Offset(50.0, 50.0),
          gesturesType: GesturesType.controller,
        );

        await tester.pump();
        await tester.pump();
        expect(outerPaintCount, outerPaintCountBeforeAnimation);

        /// 继续推进动画的若干帧（累计时长仍短于 controllerMoveDuration，确保动画进行中）
        const frameCount = 6;

        /// 记录上一帧的内部绘制次数，逐帧确认动画确实触发了内部重绘
        var previousInnerPaintCount = innerPaintCount;
        for (var i = 0; i < frameCount; i++) {
          await tester.pump(const Duration(milliseconds: 16));

          /// 倾斜动画更新时，RepaintBoundary 内部的子树应随每一帧重绘
          expect(
            innerPaintCount,
            greaterThan(previousInnerPaintCount),
            reason: 'inner subtree must repaint on animation frame $i',
          );

          /// 边界外的父级子树不应因内部动画而重绘
          expect(outerPaintCount, outerPaintCountBeforeAnimation);

          /// 将本帧绘制次数作为下一帧的比较基准
          previousInnerPaintCount = innerPaintCount;
        }

        await tiltController.dispose();
      },
    );
  });
}
