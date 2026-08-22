import 'package:driver_app/registration/driver_registration_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('registration starts as a guided four-step flow', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1000, 1800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: DriverRegistrationPage()));
    await tester.pumpAndSettle();

    expect(find.text('Data akun'), findsOneWidget);
    expect(find.text('Identitas driver'), findsOneWidget);
    expect(find.text('Dokumen driver'), findsOneWidget);
    expect(find.text('Kendaraan awal'), findsOneWidget);
    expect(find.text('Lanjutkan').hitTestable(), findsOneWidget);
    expect(find.text('Tanggal lahir (YYYY-MM-DD)'), findsNothing);
    expect(find.byIcon(Icons.visibility), findsNWidgets(2));
  });

  testWidgets('cannot skip forward before the current step is valid', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1000, 1800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: DriverRegistrationPage()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Kendaraan awal'));
    await tester.pumpAndSettle();
    expect(find.text('Nama lengkap'), findsOneWidget);

    await tester.tap(find.text('Lanjutkan').hitTestable());
    await tester.pump();
    expect(find.text('Lengkapi seluruh data akun.'), findsOneWidget);
  });
}
