import 'package:flutter/widgets.dart';

/// Supplies text direction, text style, and loose body constraints for tests.
class TestWrapper extends StatelessWidget {
  const TestWrapper({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: DefaultTextStyle(
        style: const TextStyle(
          color: Color(0xFF000000),
          fontSize: 14.0,
          letterSpacing: 0.25,
        ),
        child: ColoredBox(
          color: const Color(0x00000000),
          child: Align(alignment: Alignment.topLeft, child: child),
        ),
      ),
    );
  }
}
