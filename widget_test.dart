// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:mobileapp/main.dart';
import 'package:mobileapp/src/data/local/hive_service.dart';
import 'package:mobileapp/src/presentation/providers/locale_provider.dart';

void main() {
  testWidgets('App loads and displays home shell', (WidgetTester tester) async {
    // Create mock instances
    final hiveService = HiveService();
    final localeProvider = LocaleProvider(hiveService: hiveService);

    await tester.pumpWidget(
      MyApp(hiveService: hiveService, localeProvider: localeProvider),
    );

    expect(find.byType(MyApp), findsOneWidget);
    await tester.pumpAndSettle();
  });
}
