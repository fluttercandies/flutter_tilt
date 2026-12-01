import 'package:flutter_test/flutter_test.dart';

import '../../shared_widgets/tilt_projector_container_widget.dart';
import '../test_utils/tilt_gestures_hover_test_utils.dart';

void main() {
  group('TiltProjectorContainer :: tilt gestures hover ::', () {
    /// Hover 手势通用测试
    runTiltContainerHoverTests(
      buildWidget: ({onGestureMove, onGestureLeave}) =>
          TiltProjectorContainerWidget(
        onGestureMove: onGestureMove,
        onGestureLeave: onGestureLeave,
      ),
      childFinder: find.text('Tilt'),
      childCount: 2,
    );
  });
}
