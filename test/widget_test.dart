import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:docket/main.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  testWidgets('Docket app builds successfully',
      (WidgetTester tester) async {
    await tester.pumpWidget(const DocketApp());

    expect(find.byType(DocketApp), findsOneWidget);
  });
}