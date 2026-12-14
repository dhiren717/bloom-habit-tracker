import 'package:bloom_habit_tracker/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('checking off a habit updates today progress', (tester) async {
    await tester.pumpWidget(const BloomApp());

    expect(find.text('1 of 4 habits completed today'), findsOneWidget);
    final markAsDone = find.byTooltip('Mark as done').first;
    await tester.ensureVisible(markAsDone);
    await tester.pumpAndSettle();
    await tester.tap(markAsDone);
    await tester.pump();
    await tester.drag(find.byType(CustomScrollView).first, const Offset(0, 1200));
    await tester.pumpAndSettle();

    expect(find.text('2 of 4 habits completed today'), findsOneWidget);
  });
}
