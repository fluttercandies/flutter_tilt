import 'package:flutter/widgets.dart';
import 'package:flutter_tilt/flutter_tilt.dart';

import '../../shared_widgets/test_wrapper.dart';

class TiltParallaxWidget extends StatelessWidget {
  const TiltParallaxWidget({
    super.key,
    this.childLayout = const ChildLayout(),
    this.disable = false,
    this.fps = 60,
    this.border,
    this.borderRadius,
    this.clipBehavior = Clip.antiAlias,
    this.tiltConfig = const TiltConfig(),
    this.lightConfig = const LightConfig(),
    this.shadowConfig = const ShadowBaseConfig(),
    this.onGestureMove,
    this.onGestureLeave,
  });

  final ChildLayout childLayout;
  final bool disable;
  final int fps;
  final BoxBorder? border;
  final BorderRadiusGeometry? borderRadius;
  final Clip clipBehavior;
  final TiltConfig tiltConfig;
  final LightConfig lightConfig;
  final ShadowBaseConfig shadowConfig;
  final void Function(TiltDataModel, GesturesType)? onGestureMove;
  final void Function(TiltDataModel, GesturesType)? onGestureLeave;

  @override
  Widget build(BuildContext context) {
    return TestWrapper(
      key: const Key('tilt_scaffold'),
      child: SizedBox(
        width: 30,
        height: 30,
        child: Center(
          child: Tilt(
            key: const Key('tilt_widget'),
            disable: disable,
            fps: fps,
            tiltConfig: tiltConfig.copyWith(enableGestureSensors: false),
            onGestureMove: onGestureMove,
            onGestureLeave: onGestureLeave,
            child: TiltBaseContainer(
              childLayout: childLayout,
              border: border,
              borderRadius: borderRadius,
              clipBehavior: clipBehavior,
              lightConfig: lightConfig,
              shadowConfig: shadowConfig,
              child: const SizedBox(
                width: 10,
                height: 10,
                child: Text('Tilt'),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
