import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_wrapper.dart';

void main() {
  testWidgets('keeps a fixed-size child at the top left', (tester) async {
    await tester.pumpWidget(
      const TestWrapper(
        key: ValueKey<String>('surface'),
        child: SizedBox(
          key: ValueKey<String>('child'),
          width: 30,
          height: 20,
          child: Text('test'),
        ),
      ),
    );

    final child = find.byKey(const ValueKey<String>('child'));
    final surface = find.byKey(const ValueKey<String>('surface'));
    expect(tester.getTopLeft(child), Offset.zero);
    expect(tester.getSize(child), const Size(30, 20));
    expect(tester.getSize(surface), tester.getSize(find.byType(Align)));
    expect(surface.hitTestable(at: Alignment.center), findsOneWidget);
    expect(find.text('test'), findsOneWidget);
  });

  testWidgets('gives scroll views a bounded viewport', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      TestWrapper(
        child: ListView(
          controller: controller,
          children: const [SizedBox(height: 2000)],
        ),
      ),
    );

    await tester.drag(find.byType(ListView), const Offset(0, -100));
    await tester.pumpAndSettle();
    expect(controller.offset, greaterThan(0));
  });
}
