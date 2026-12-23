# Buku Kontak

Aplikasi Flutter untuk menyimpan dan mengelola kontak keluarga, teman, dan kampus. Data tersimpan di perangkat, jadi aplikasi bisa dipakai tanpa internet dan tanpa akun.

Dibuat untuk Ujian Akhir Semester mata kuliah Pemrograman Mobile.

| | |
| --- | --- |
| **Nama** | I Putu Rezya Arisiana Satya |
| **NIM** | 2401010029 |
| **Kelas** | SI Pagi 1 |

## Tampilan

| Daftar kontak | Detail | Form | Mode gelap |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/daftar.png" width="200" alt="Halaman daftar kontak"> | <img src="docs/screenshots/detail.png" width="200" alt="Halaman detail kontak"> | <img src="docs/screenshots/form.png" width="200" alt="Halaman form edit kontak"> | <img src="docs/screenshots/gelap.png" width="200" alt="Daftar kontak dalam mode gelap"> |

Kontak pada gambar adalah data contoh.

## Fitur

- **Tambah, lihat, ubah, dan hapus kontak.** Setiap kontak berisi nama, nomor HP, email, dan grup.
- **Konfirmasi sebelum menghapus.** Kontak yang dihapus dengan digeser bisa dikembalikan lewat tombol **Urungkan**.
- **Favorit.** Kontak favorit selalu tampil di urutan teratas.
- **Pencarian** berdasarkan nama atau nomor HP.
- **Filter grup:** Keluarga, Teman, dan Kampus.
- **Gerakan geser:** ke kanan untuk favorit, ke kiri untuk menghapus.
- **Salin** nomor HP dan email dari halaman detail.
- **Mode terang dan gelap.** Awalnya mengikuti pengaturan perangkat dan bisa diganti lewat tombol di halaman utama.

### Validasi form

| Isian | Aturan |
| --- | --- |
| Nama | Wajib diisi |
| Nomor HP | Wajib diisi, 10–13 digit angka |
| Email | Wajib diisi, format harus valid |

## Teknologi

- [Flutter](https://flutter.dev) (dibuat dengan versi 3.47.2) dan Dart 3.13
- [`shared_preferences`](https://pub.dev/packages/shared_preferences) untuk penyimpanan lokal
- Font Plus Jakarta Sans ([lisensi OFL](assets/fonts/OFL.txt))

## Cara menjalankan

Pastikan [Flutter](https://docs.flutter.dev/get-started) sudah terpasang, dengan Dart 3.13.2 atau lebih baru.

```sh
git clone https://github.com/Zyaasat/buku-kontak.git
cd buku-kontak
flutter pub get
flutter run
```

Untuk membuat file APK:

```sh
flutter build apk
```

<details>
<summary>Menjalankan di Chrome dengan kontak yang tetap tersimpan</summary>

`flutter run -d chrome` membuka profil Chrome sementara, sehingga kontak tidak tersimpan antar-sesi. Gunakan web server sebagai gantinya:

```sh
flutter run -d web-server --web-hostname localhost --web-port 8080
```

Lalu buka http://localhost:8080 di Chrome biasa, bukan Incognito.

Di VS Code, cara yang sama tersedia lewat konfigurasi **Buku Kontak: Chrome akun saya** (F5) atau task **Flutter: Web (kontak tersimpan)**. Gunakan salah satu saja agar port 8080 tidak bentrok.

Kontak disimpan di localStorage browser, terpisah untuk setiap profil dan alamat. Kontak tidak akan muncul jika Anda mengganti port, memakai `127.0.0.1` sebagai pengganti `localhost`, atau menghapus data situs.

</details>

## Struktur kode

```text
lib/
├── main.dart                          Titik awal aplikasi dan pengaturan tema
├── models/contact_model.dart          Class Contact, toJson, dan fromJson
├── services/
│   └── contact_storage_service.dart   Baca dan tulis kontak ke penyimpanan
├── screens/
│   ├── contact_list_screen.dart       Daftar, pencarian, dan filter
│   ├── contact_detail_screen.dart     Detail kontak
│   └── contact_form_screen.dart       Form tambah dan edit
├── widgets/                           Kartu, avatar, dan dialog hapus
└── theme/app_theme.dart               Warna dan gaya tampilan
```

## Penyimpanan data

Seluruh kontak diubah menjadi teks JSON, lalu disimpan dengan `shared_preferences`. Contoh isinya:

```json
[
  {
    "id": "1",
    "nama": "Ayu Lestari",
    "nomorHp": "081234567801",
    "email": "ayu@email.com",
    "grup": "Keluarga",
    "isFavorite": true
  }
]
```

## Pengujian

```sh
flutter analyze
flutter test
```

Tes mencakup model kontak, halaman daftar, dan halaman detail, termasuk tampilan pada beberapa ukuran layar dan ukuran teks.
