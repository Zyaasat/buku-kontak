import 'package:flutter_test/flutter_test.dart';

import 'package:contactbook/models/contact_model.dart';

void main() {
  group('Contact Model Test', () {
    test('Membuat objek Contact dengan benar', () {
      const contact = Contact(
        id: '1001',
        nama: 'Rezya Satya',
        nomorHp: '081234567890',
        email: 'rezya@example.com',
        grup: 'Kampus',
      );

      expect(contact.id, '1001');
      expect(contact.nama, 'Rezya Satya');
      expect(contact.nomorHp, '081234567890');
      expect(contact.email, 'rezya@example.com');
      expect(contact.grup, 'Kampus');
      expect(contact.isFavorite, false);
    });

    test('toJson menghasilkan data yang sesuai', () {
      const contact = Contact(
        id: '1001',
        nama: 'Rezya Satya',
        nomorHp: '081234567890',
        email: 'rezya@example.com',
        grup: 'Kampus',
        isFavorite: true,
      );

      final json = contact.toJson();

      expect(json['id'], '1001');
      expect(json['nama'], 'Rezya Satya');
      expect(json['nomorHp'], '081234567890');
      expect(json['email'], 'rezya@example.com');
      expect(json['grup'], 'Kampus');
      expect(json['isFavorite'], true);
    });

    test('fromJson mengembalikan objek Contact', () {
      final json = <String, dynamic>{
        'id': '1002',
        'nama': 'Made Arya',
        'nomorHp': '081298765432',
        'email': 'made@example.com',
        'grup': 'Teman',
        'isFavorite': false,
      };

      final contact = Contact.fromJson(json);

      expect(contact.id, '1002');
      expect(contact.nama, 'Made Arya');
      expect(contact.nomorHp, '081298765432');
      expect(contact.grup, 'Teman');
      expect(contact.isFavorite, false);
    });

    test('copyWith dapat mengubah favorit', () {
      const contact = Contact(
        id: '1003',
        nama: 'Komang Putra',
        nomorHp: '081234567890',
        email: 'komang@example.com',
        grup: 'Keluarga',
        isFavorite: false,
      );

      final updated = contact.copyWith(isFavorite: true);

      expect(updated.isFavorite, true);
      expect(contact.isFavorite, false);
      expect(updated.id, contact.id);
    });

    test('Status favorit lama default false', () {
      final json = <String, dynamic>{
        'id': '1004',
        'nama': 'Putu Adi',
        'nomorHp': '081234567890',
        'email': 'putu@example.com',
        'grup': 'Kampus',
      };

      final contact = Contact.fromJson(json);

      expect(contact.isFavorite, false);
    });

    test('Konversi JSON mempertahankan data', () {
      const original = Contact(
        id: '1005',
        nama: 'Ni Luh Sari',
        nomorHp: '081234567890',
        email: 'sari@example.com',
        grup: 'Keluarga',
        isFavorite: true,
      );

      final restored = Contact.fromJson(original.toJson());

      expect(restored.id, original.id);
      expect(restored.nama, original.nama);
      expect(restored.nomorHp, original.nomorHp);
      expect(restored.email, original.email);
      expect(restored.grup, original.grup);
      expect(restored.isFavorite, original.isFavorite);
    });
  });
}
