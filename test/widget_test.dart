import 'package:flutter_test/flutter_test.dart';
import 'package:pv_reunion/main.dart';

void main() {
  testWidgets('App renders', (WidgetTester tester) async {
    await tester.pumpWidget(const PvReunionApp());
    expect(find.text('Mes PV de Réunion'), findsOneWidget);
  });
}
