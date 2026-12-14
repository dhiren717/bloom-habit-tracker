import 'package:bloom_habit_tracker/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('checking off a habit updates today progress', (tester) async {
    await tester.pumpWidget(const BloomApp());

    expect(find.text('1 of 4 habits completed today'), findsOneWidget);
    await tester.tap(find.byTooltip('Mark as done').first);
    await tester.pump();

    expect(find.text('2 of 4 habits completed today'), findsOneWidget);
  });
}
