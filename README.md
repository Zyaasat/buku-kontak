# contactbook

A new Flutter project.

## Menjalankan di Chrome dengan penyimpanan kontak tetap

Untuk F5, pilih konfigurasi **Buku Kontak: Chrome akun saya** di Run and Debug.
Konfigurasi ini menjalankan web server tanpa membuka profil Chrome sementara.
Buka alamat di bawah secara manual di jendela Chrome yang sudah login.
Dukungan debugging mode web-server terbatas; untuk menghubungkan debugger Dart,
gunakan Dart Debug Extension di profil Chrome tersebut.

Alternatifnya, jalankan task VS Code **Flutter: Web (kontak tersimpan)** atau
perintah berikut. Gunakan salah satu cara saja agar port 8080 tidak bentrok.

```sh
flutter run -d web-server --web-hostname localhost --web-port 8080 -t lib/main.dart
```

Buka http://localhost:8080 di Chrome biasa dengan profil yang sama setiap kali
(bukan Incognito atau jendela debug sementara Flutter). Setelah server dihentikan,
jalankan kembali task tersebut dan buka alamat yang sama.

Kontak disimpan oleh `shared_preferences` ke localStorage browser. Penyimpanan
terpisah untuk setiap profil dan origin (protokol, hostname, serta port).
Jangan berganti antara `localhost` dan `127.0.0.1`, mengganti port, atau menghapus
data situs jika ingin mempertahankan kontak. Perintah `flutter run -d chrome`
membuka profil debug sementara sehingga tidak cocok untuk menyimpan kontak
antar-sesi. Opsi baru ini tidak memindahkan data dari profil debug sebelumnya.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
