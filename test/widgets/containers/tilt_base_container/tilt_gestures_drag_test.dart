import 'package:flutter_tilt/flutter_tilt.dart';

import '../test_utils/tilt_gestures_drag_test_utils.dart';

void main() {
  /// 容器拖动与滚动通用测试
  runTiltContainerDragTests(
    containerName: 'TiltBaseContainer',
    buildContainer: (child) => TiltBaseContainer(child: child),
    childCount: 1,
  );
}
