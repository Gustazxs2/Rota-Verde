import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rota_verde/main.dart';

void main() {
  testWidgets('Rota Verde inicia corretamente', (WidgetTester tester) async {
    await tester.pumpWidget(const RotaVerdeApp());

    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
