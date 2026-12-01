import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tilt/src/models/tilt_data_model.dart';

void main() {
  group('TiltDataModel ::', () {
    test('hashCode', () {
      final tiltDataModel = TiltDataModel(
        width: 1,
        height: 1,
        position: const Offset(5, 5),
        areaProgress: Offset.zero,
        transform: Matrix4.identity(),
        angle: Offset.zero,
      );
      final tiltDataModel2 = TiltDataModel(
        width: 1,
        height: 1,
        position: const Offset(5, 5),
        areaProgress: Offset.zero,
        transform: Matrix4.identity(),
        angle: Offset.zero,
      );
      expect(identical(tiltDataModel, tiltDataModel2), isFalse);
      expect(tiltDataModel, tiltDataModel2);
      expect(tiltDataModel.hashCode, tiltDataModel2.hashCode);
      final differentPosition = TiltDataModel(
        width: 1,
        height: 1,
        position: const Offset(6, 5),
        areaProgress: Offset.zero,
        transform: Matrix4.identity(),
        angle: Offset.zero,
      );
      final differentTransform = TiltDataModel(
        width: 1,
        height: 1,
        position: const Offset(5, 5),
        areaProgress: Offset.zero,
        transform: Matrix4.zero(),
        angle: Offset.zero,
      );
      expect(tiltDataModel, isNot(differentPosition));
      expect(tiltDataModel, isNot(differentTransform));
    });
  });
}
