import 'package:flutter_test/flutter_test.dart';

import '../../shared_widgets/tilt_base_container_widget.dart';
import '../test_utils/tilt_gestures_hover_test_utils.dart';

void main() {
  group('TiltBaseContainer :: tilt gestures hover ::', () {
    /// Hover 手势通用测试
    runTiltContainerHoverTests(
      buildWidget: ({onGestureMove, onGestureLeave}) => TiltBaseContainerWidget(
        onGestureMove: onGestureMove,
        onGestureLeave: onGestureLeave,
      ),
      childFinder: find.text('Tilt'),
      childCount: 1,
    );
  });
}
