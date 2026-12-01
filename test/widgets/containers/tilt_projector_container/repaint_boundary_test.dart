import 'package:flutter_tilt/flutter_tilt.dart';

import '../test_utils/tilt_repaint_boundary_test_utils.dart';

void main() {
  /// RepaintBoundary 通用测试
  runTiltContainerRepaintBoundaryTests(
    containerName: 'TiltProjectorContainer',
    buildTilt: (tiltController, innerPaintCounter) => Tilt(
      tiltController: tiltController,
      tiltConfig: const TiltConfig(
        enableGestureSensors: false,
        controllerMoveDuration: Duration(milliseconds: 300),
      ),
      child: TiltProjectorContainer(child: innerPaintCounter),
    ),
  );
}
