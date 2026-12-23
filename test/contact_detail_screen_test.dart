import 'package:contactbook/models/contact_model.dart';
import 'package:contactbook/screens/contact_detail_screen.dart';
import 'package:contactbook/screens/contact_form_screen.dart';
import 'package:contactbook/services/contact_storage_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

const _contact = Contact(
  id: 'detail-test',
  nama: 'Nadia Putri',
  nomorHp: '081234567890',
  email: 'nadia@example.com',
  grup: 'Teman',
);

Future<void> _showDetail(
  WidgetTester tester, {
  Contact contact = _contact,
  Size size = const Size(1024, 900),
  double textScale = 1,
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute(
                builder: (_) => ContactDetailScreen(contact: contact),
              ),
            ),
            child: const Text('Buka kontak'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Buka kontak'));
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  for (final size in [
    const Size(320, 640),
    const Size(390, 844),
    const Size(1024, 900),
  ]) {
    testWidgets('Long contact details fit a ${size.width.toInt()}px screen', (
      tester,
    ) async {
      final contact = _contact.copyWith(
        nama: 'Nadia Putri Kusuma Wijayanti',
        email: 'nadia.putri.kusuma.wijayanti@example-university.ac.id',
        grup: 'Teman dari komunitas kampus dan keluarga',
      );
      await _showDetail(tester, contact: contact, size: size);

      expect(find.text(contact.nama), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text('Hapus Kontak'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Large text, Unicode names and missing values remain usable', (
    tester,
  ) async {
    await _showDetail(
      tester,
      contact: _contact.copyWith(nama: '👩🏽‍💻 Putri', nomorHp: '', email: ''),
      size: const Size(320, 640),
      textScale: 2,
    );

    expect(find.text('👩🏽‍💻P'), findsOneWidget);
    expect(find.text('Belum ditambahkan'), findsNWidgets(2));
    expect(
      tester
          .widget<IconButton>(
            find.byWidgetPredicate(
              (widget) =>
                  widget is IconButton && widget.tooltip == 'Salin Email',
            ),
          )
          .onPressed,
      isNull,
    );
    await tester.ensureVisible(find.text('Hapus Kontak'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Copy buttons send the correct contact value to the clipboard', (
    tester,
  ) async {
    String? copiedText;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copiedText = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await _showDetail(tester);

    await tester.tap(find.byTooltip('Salin Nomor HP'));
    await tester.pumpAndSettle();
    expect(copiedText, _contact.nomorHp);
    expect(find.text('Nomor HP berhasil disalin'), findsOneWidget);

    await tester.tap(find.byTooltip('Salin Email'));
    await tester.pumpAndSettle();
    expect(copiedText, _contact.email);
    expect(find.text('Email berhasil disalin'), findsOneWidget);
  });

  testWidgets('Both favorite controls update the same persisted state', (
    tester,
  ) async {
    final storage = ContactStorageService();
    await storage.addContact(_contact);
    await _showDetail(tester);

    await tester.tap(find.byTooltip('Jadikan favorit'));
    await tester.pumpAndSettle();
    expect((await storage.getContacts()).single.isFavorite, isTrue);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect((await storage.getContacts()).single.isFavorite, isFalse);
    expect(find.byTooltip('Jadikan favorit'), findsOneWidget);
  });

  testWidgets('Favorite state rolls back when persistence fails', (
    tester,
  ) async {
    await _showDetail(tester);

    await tester.tap(find.byTooltip('Jadikan favorit'));
    await tester.pumpAndSettle();

    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
    expect(find.textContaining('Gagal mengubah favorit'), findsOneWidget);
  });

  testWidgets('Edit returns the updated contact to the detail screen', (
    tester,
  ) async {
    final storage = ContactStorageService();
    await storage.addContact(_contact);
    await _showDetail(tester);
    await tester.tap(find.text('Edit Kontak'));
    await tester.pumpAndSettle();
    expect(find.byType(ContactFormScreen), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'Nadia Kusuma');
    await tester.ensureVisible(find.text('Simpan Perubahan'));
    await tester.tap(find.text('Simpan Perubahan'));
    await tester.pumpAndSettle();

    expect(find.text('Nadia Kusuma'), findsOneWidget);
    expect(find.text('NK'), findsOneWidget);
    expect((await storage.getContacts()).single.nama, 'Nadia Kusuma');
  });

  testWidgets(
    'Deleting requires confirmation and returns to the previous page',
    (tester) async {
      final storage = ContactStorageService();
      await storage.addContact(_contact);
      await _showDetail(tester);

      await tester.tap(find.text('Hapus Kontak'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      expect(await storage.getContacts(), hasLength(1));

      await tester.tap(find.text('Hapus Kontak'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();
      expect(await storage.getContacts(), isEmpty);
      expect(find.text('Buka kontak'), findsOneWidget);
    },
  );
}
