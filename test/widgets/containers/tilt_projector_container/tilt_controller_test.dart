import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tilt/flutter_tilt.dart';

import '../../shared_widgets/tilt_projector_container_widget.dart';
import '../test_utils/tilt_controller_test_utils.dart';

void main() {
  /// TiltController 通用测试
  runTiltContainerControllerTests(
    containerName: 'TiltProjectorContainer',
    buildWidget: ({
      tiltController,
      tiltConfig,
      onGestureMove,
      onGestureLeave,
    }) =>
        TiltProjectorContainerWidget(
      tiltController: tiltController,
      tiltConfig: tiltConfig ?? const TiltConfig(),
      onGestureMove: onGestureMove,
      onGestureLeave: onGestureLeave,
    ),
    childFinder: find.text('Tilt'),
    childCount: 2,
  );
}
