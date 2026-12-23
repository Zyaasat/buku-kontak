import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/contact_model.dart';

class ContactStorageService {
  static const String _storageKey = 'contactbook_contacts';

  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  // Mengambil seluruh kontak dari penyimpanan lokal
  Future<List<Contact>> getContacts() async {
    final String? jsonString = await _prefs.getString(_storageKey);

    if (jsonString == null || jsonString.isEmpty) {
      return [];
    }

    final List<dynamic> decoded = jsonDecode(jsonString) as List<dynamic>;

    final contacts = decoded.map((item) {
      return Contact.fromJson(Map<String, dynamic>.from(item as Map));
    }).toList();

    return _sortContacts(contacts);
  }

  // Menyimpan seluruh daftar kontak menjadi JSON
  Future<void> saveContacts(List<Contact> contacts) async {
    final List<Map<String, dynamic>> jsonList = contacts
        .map((contact) => contact.toJson())
        .toList();

    final String jsonString = jsonEncode(jsonList);

    await _prefs.setString(_storageKey, jsonString);
  }

  // Menambahkan kontak baru
  Future<void> addContact(Contact contact) async {
    final contacts = await getContacts();

    if (contacts.any((item) => item.id == contact.id)) {
      throw StateError('ID kontak sudah digunakan');
    }

    contacts.add(contact);

    await saveContacts(contacts);
  }

  // Memperbarui kontak berdasarkan ID
  Future<void> updateContact(Contact updatedContact) async {
    final contacts = await getContacts();

    final index = contacts.indexWhere(
      (contact) => contact.id == updatedContact.id,
    );

    if (index == -1) {
      throw StateError('Kontak tidak ditemukan');
    }

    contacts[index] = updatedContact;

    await saveContacts(contacts);
  }

  // Menghapus kontak berdasarkan ID
  Future<void> deleteContact(String id) async {
    final contacts = await getContacts();

    contacts.removeWhere((contact) => contact.id == id);

    await saveContacts(contacts);
  }

  // Mengubah status favorit kontak
  Future<void> toggleFavorite(String id) async {
    final contacts = await getContacts();

    final index = contacts.indexWhere((contact) => contact.id == id);

    if (index == -1) {
      throw StateError('Kontak tidak ditemukan');
    }

    final contact = contacts[index];

    contacts[index] = contact.copyWith(isFavorite: !contact.isFavorite);

    await saveContacts(contacts);
  }

  // Menempatkan kontak favorit di urutan atas
  List<Contact> _sortContacts(List<Contact> contacts) {
    contacts.sort((a, b) {
      if (a.isFavorite != b.isFavorite) {
        return a.isFavorite ? -1 : 1;
      }

      return a.nama.toLowerCase().compareTo(b.nama.toLowerCase());
    });

    return contacts;
  }
}
