import 'package:contactbook/main.dart';
import 'package:contactbook/models/contact_model.dart';
import 'package:contactbook/services/contact_storage_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

Contact _contact(int i, {bool favorite = false}) => Contact(
  id: '$i',
  nama: 'Kontak ${i.toString().padLeft(2, '0')}',
  nomorHp: '0812345678${i.toString().padLeft(2, '0')}',
  email: 'kontak$i@example.com',
  grup: 'Teman',
  isFavorite: favorite,
);

Future<void> _openApp(
  WidgetTester tester, {
  required Size size,
  List<Contact> contacts = const [],
  double textScale = 1,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);

  await ContactStorageService().saveContacts(contacts);
  await tester.pumpWidget(const ContactBookApp());
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets('App name is shown in the AppBar', (tester) async {
    await _openApp(tester, size: const Size(390, 844));

    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Buku Kontak'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('Favorites are listed first', (tester) async {
    await _openApp(
      tester,
      size: const Size(390, 844),
      contacts: [_contact(1), _contact(2, favorite: true)],
    );

    expect(find.byType(ListView), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Kontak 02')).dy,
      lessThan(tester.getTopLeft(find.text('Kontak 01')).dy),
    );
  });

  testWidgets('Last contact is reachable and search stays visible', (
    tester,
  ) async {
    await _openApp(
      tester,
      size: const Size(390, 844),
      contacts: [for (var i = 1; i <= 30; i++) _contact(i)],
    );

    for (var i = 0; i < 12; i++) {
      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();
    }

    expect(find.text('Kontak 30').hitTestable(), findsOneWidget);
    expect(find.byType(TextField).hitTestable(), findsOneWidget);
    // Kolom pencarian menempel tepat di bawah AppBar.
    expect(
      tester.getTopLeft(find.byType(TextField)).dy,
      closeTo(tester.getBottomLeft(find.byType(AppBar)).dy + 14, 1),
    );
  });

  testWidgets('Search filters the list', (tester) async {
    await _openApp(
      tester,
      size: const Size(390, 844),
      contacts: [_contact(1), _contact(2)],
    );

    await tester.enterText(find.byType(TextField), 'kontak 02');
    await tester.pumpAndSettle();

    expect(find.text('Kontak 02'), findsOneWidget);
    expect(find.text('Kontak 01'), findsNothing);
  });

  testWidgets('Pulling down reloads the contacts', (tester) async {
    await _openApp(
      tester,
      size: const Size(390, 844),
      contacts: [_contact(1)],
    );
    await ContactStorageService().addContact(_contact(2));

    await tester.fling(find.text('Kontak 01'), const Offset(0, 350), 1000);
    await tester.pumpAndSettle();

    expect(find.text('Kontak 02'), findsOneWidget);
  });

  for (final (size, scale) in [
    (const Size(320, 568), 1.0),
    (const Size(320, 568), 2.0),
    (const Size(740, 360), 1.0),
    (const Size(1280, 800), 1.0),
  ]) {
    testWidgets('List fits ${size.width}x${size.height} at ${scale}x text', (
      tester,
    ) async {
      await _openApp(
        tester,
        size: size,
        textScale: scale,
        contacts: [for (var i = 1; i <= 8; i++) _contact(i)],
      );

      final lastContact = find.text('Kontak 08').hitTestable();

      // Gulir dari tepi kiri, di atas tombol tambah, agar tidak
      // mengenai tombol tambah.
      final left = size.width > 760 ? (size.width - 760) / 2 : 0.0;
      for (var i = 0; i < 40 && lastContact.evaluate().isEmpty; i++) {
        await tester.dragFrom(
          Offset(left + 10, size.height - 90),
          const Offset(0, -80),
        );
        await tester.pumpAndSettle();
      }

      expect(tester.takeException(), isNull);
      expect(lastContact, findsOneWidget);
    });
  }
}
