import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gplx_a1/main.dart';

void main() {
  testWidgets('GplxApp khởi động thành công', (WidgetTester tester) async {
    // Build app
    await tester.pumpWidget(const GplxApp());
    await tester.pumpAndSettle();

    // Kiểm tra app render được (không crash)
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
