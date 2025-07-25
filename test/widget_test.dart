// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:puntualito/main.dart';

void main() {
  testWidgets('La app muestra la pantalla de registro de asistencia', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const AsistApp());

    // Verifica que el título de la app esté presente
    expect(find.text('AsistApp WiFi - Registro'), findsOneWidget);

    // Verifica que el botón de registrar asistencia esté presente
    expect(find.text('Registrar Asistencia'), findsOneWidget);

    // Verifica que el nombre de ejemplo esté presente
    expect(find.text('Juan Pérez'), findsOneWidget);
  });
}
