import 'package:flutter_test/flutter_test.dart';
import 'package:gym_dashboard/main.dart';

void main() {
  testWidgets('dashboard renders', (tester) async {
    await tester.pumpWidget(const GymApp());
    expect(find.text('Dashboard'), findsWidgets);
    expect(find.text('Active Members'), findsOneWidget);
  });
}
