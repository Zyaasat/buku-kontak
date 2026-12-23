import 'package:flutter_test/flutter_test.dart';
import 'package:contactbook/main.dart';

import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    // Siapkan penyimpanan lokal palsu untuk setiap test.
    // Data akan kosong kembali pada awal pengujian.
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets('Displays the empty contact list', (WidgetTester tester) async {
    // Menjalankan aplikasi ContactBook.
    await tester.pumpWidget(const ContactBookApp());

    // Menunggu proses pemuatan data selesai.
    await tester.pumpAndSettle();

    // Memastikan halaman utama tampil.
    expect(find.text('Buku Kontak'), findsOneWidget);

    // Memastikan empty state muncul.
    expect(find.text('Belum Ada Kontak'), findsOneWidget);

    // Memastikan tombol tambah kontak tersedia.
    expect(find.text('Tambah Kontak'), findsOneWidget);
  });
}
