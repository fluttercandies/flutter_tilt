import 'package:flutter_tilt/flutter_tilt.dart';

import '../test_utils/tilt_gestures_drag_test_utils.dart';

void main() {
  /// 容器拖动与滚动通用测试
  runTiltContainerDragTests(
    containerName: 'TiltProjectorContainer',
    buildContainer: (child) => TiltProjectorContainer(
      shadowConfig: const ShadowProjectorConfig(
        projectorScaleFrom: 2,
        projectorScaleTo: 1,
        projectorBlurSigmaFrom: 2,
        projectorBlurSigmaTo: 1,
      ),
      child: child,
    ),
    childCount: 2,
  );
}
