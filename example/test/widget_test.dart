import 'package:amharic_datepicker/amharic_datepicker.dart';
import 'package:amharic_datepicker_example/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('example app builds every demo', (tester) async {
    await tester.pumpWidget(const ExampleApp());
    expect(find.text('Basic'), findsOneWidget);
    expect(find.byType(AmharicDatePicker), findsWidgets);
  });
}
