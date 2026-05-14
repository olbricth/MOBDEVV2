import 'package:flutter_test/flutter_test.dart';
import 'package:ikotrak/main.dart';

void main() {
  testWidgets('App loads successfully',
          (WidgetTester tester) async {

        await tester.pumpWidget(const VulcanizeApp());

        expect(find.byType(VulcanizeApp), findsOneWidget);
      });
}