import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tilt/flutter_tilt.dart';

import '../../../shared_widgets/test_wrapper.dart';

/// 注册容器拖动与滚动通用测试
///
/// [buildContainer] 构造被测容器，[childCount] 为 Tilt 子节点数量。
void runTiltContainerDragTests({
  required String containerName,
  required Widget Function(Widget child) buildContainer,
  required int childCount,
}) {
  group('$containerName :: tilt gestures drag ::', () {
    testWidgets('scroll', (WidgetTester tester) async {
      final childFinder = find.text('Tilt');
      final scrollFinder = find.byKey(const Key('scroll'));
      final scrollController = ScrollController();

      debugDefaultTargetPlatformOverride = TargetPlatform.windows;

      /// 回调赋值
      await tester.pumpWidget(
        TestWrapper(
          child: ListView(
            controller: scrollController,
            children: <Widget>[
              Tilt(
                key: const Key('tilt_widget'),
                child: buildContainer(
                  const SizedBox(
                    width: 100,
                    height: 100,
                    child: Text('Tilt'),
                  ),
                ),
              ),
              const SizedBox(key: Key('scroll'), height: 100, width: 100),
              const SizedBox(height: 1000),
            ],
          ),
        ),
      );
      debugDefaultTargetPlatformOverride = null;

      /// onVerticalDragUpdate
      await tester.timedDrag(
        childFinder.first,
        const Offset(0.0, -100.0),
        const Duration(milliseconds: 1000),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();
      expect(scrollController.offset, 0.0);
      expect(childFinder, findsNWidgets(childCount));

      /// onHorizontalDragUpdate
      await tester.timedDrag(
        childFinder.first,
        const Offset(-100.0, 0.0),
        const Duration(milliseconds: 1000),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();
      expect(scrollController.offset, 0.0);
      expect(childFinder, findsNWidgets(childCount));

      /// scroll
      await tester.timedDrag(
        scrollFinder,
        const Offset(0.0, -100.0),
        const Duration(milliseconds: 1000),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();
      expect(scrollController.offset, 100.0);
      expect(childFinder, findsNothing);
    });
  });
}
