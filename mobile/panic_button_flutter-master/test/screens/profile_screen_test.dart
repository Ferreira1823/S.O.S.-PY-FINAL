import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:panic_button_flutter/screens/profile_screen.dart';
import 'package:panic_button_flutter/services/storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late StorageService storage;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    storage = StorageService();
    await storage.init();
  });

  testWidgets('does not invent personal or medical profile values',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: const ProfileScreen(isMandatory: true),
      routes: {'/home': (_) => const Scaffold(body: Text('HOME'))},
    ));
    await tester.pump(const Duration(milliseconds: 100));

    final fields = tester.widgetList<TextField>(find.byType(TextField)).toList();
    expect(fields, hasLength(5));
    expect(fields.every((field) => field.controller?.text.isEmpty ?? true), isTrue);
    expect(find.text('No especificado'), findsOneWidget);

    final switches = tester.widgetList<Switch>(find.byType(Switch)).toList();
    expect(switches, hasLength(2));
    expect(switches.every((control) => !control.value), isTrue);
  });

  testWidgets('saves the profile locally without sharing medical notes by default',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: const ProfileScreen(isMandatory: true),
      routes: {'/home': (_) => const Scaffold(body: Text('HOME'))},
    ));
    await tester.pump(const Duration(milliseconds: 100));

    await tester.enterText(find.byType(TextField).first, 'Persona de prueba');
    await tester.tap(find.text('FINALIZAR Y CONTINUAR'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final saved = jsonDecode(storage.userProfile!) as Map<String, dynamic>;
    expect(saved['fullName'], 'Persona de prueba');
    expect(saved['shareMedical'], isFalse);
    expect(saved.containsKey('medicalNotes'), isFalse);
    expect(find.text('HOME'), findsOneWidget);
  });
}