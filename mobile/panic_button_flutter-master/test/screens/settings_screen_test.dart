import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:panic_button_flutter/screens/about_screen.dart';
import 'package:panic_button_flutter/screens/settings_screen.dart';

void main() {
  testWidgets('lists only implemented settings destinations',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: SettingsScreen()),
    );

    expect(find.text('Perfil del ciudadano'), findsOneWidget);
    expect(find.text('Contactos de emergencia'), findsOneWidget);
    expect(find.text('Historial de alertas'), findsOneWidget);
    expect(find.text('Permisos del dispositivo'), findsOneWidget);
    expect(find.text('Seguimiento GPS'), findsOneWidget);
    expect(find.text('Acerca de S.O.S.PY'), findsOneWidget);

    expect(find.text('Código de Seguridad'), findsNothing);
    expect(find.text('Conexión Dashboard'), findsNothing);
  });

  testWidgets('opens the existing about screen from settings',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: SettingsScreen()),
    );

    final aboutTile = find.text('Acerca de S.O.S.PY');
    await tester.ensureVisible(aboutTile);
    await tester.tap(aboutTile);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(AboutScreen), findsOneWidget);
    expect(find.text('ACERCA DE'), findsOneWidget);
  });
}
