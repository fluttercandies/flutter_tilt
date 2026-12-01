import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tilt/src/enums.dart';
import 'package:flutter_tilt/src/models/tilt_stream_model.dart';

void main() {
  group('TiltStreamModel ::', () {
    test('hashCode', () {
      const tiltStreamModel = TiltStreamModel(
        position: Offset(5, 5),
        gesturesType: GesturesType.controller,
      );
      // A runtime position ensures this is not canonicalized with the first.
      final position =
          Offset(tiltStreamModel.position.dx, tiltStreamModel.position.dy);
      final tiltStreamModel2 = TiltStreamModel(
        position: position,
        gesturesType: GesturesType.controller,
      );
      expect(identical(tiltStreamModel, tiltStreamModel2), isFalse);
      expect(tiltStreamModel, tiltStreamModel2);
      expect(tiltStreamModel.hashCode, tiltStreamModel2.hashCode);
      expect(
        tiltStreamModel,
        isNot(const TiltStreamModel(position: Offset(6, 5))),
      );
      expect(
        tiltStreamModel,
        isNot(
          const TiltStreamModel(
            position: Offset(5, 5),
            gesturesType: GesturesType.touch,
          ),
        ),
      );
      expect(
        tiltStreamModel,
        isNot(const TiltStreamModel(position: Offset(5, 5), isActive: false)),
      );
    });
  });
}
