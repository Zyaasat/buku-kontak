class Contact {
  final String id;
  final String nama;
  final String nomorHp;
  final String email;
  final String grup;
  final bool isFavorite;

  const Contact({
    required this.id,
    required this.nama,
    required this.nomorHp,
    required this.email,
    required this.grup,
    this.isFavorite = false,
  });

  // Mengubah objek Contact menjadi Map JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama': nama,
      'nomorHp': nomorHp,
      'email': email,
      'grup': grup,
      'isFavorite': isFavorite,
    };
  }

  // Mengubah Map JSON menjadi objek Contact
  factory Contact.fromJson(Map<String, dynamic> json) {
    return Contact(
      id: json['id'] as String,
      nama: json['nama'] as String,
      nomorHp: json['nomorHp'] as String,
      email: json['email'] as String,
      grup: json['grup'] as String,
      isFavorite: json['isFavorite'] as bool? ?? false,
    );
  }

  // Membuat objek baru dengan beberapa nilai yang diubah
  Contact copyWith({
    String? id,
    String? nama,
    String? nomorHp,
    String? email,
    String? grup,
    bool? isFavorite,
  }) {
    return Contact(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      nomorHp: nomorHp ?? this.nomorHp,
      email: email ?? this.email,
      grup: grup ?? this.grup,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
