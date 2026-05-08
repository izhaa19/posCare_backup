class UserModel {
  final int id;
  final String username;
  final String email;
  final String noTelp;
  final String nik;
  final String namaLengkap;
  final String profileImageUrl;
  final String role;

  UserModel({
    required this.id,
    required this.username,
    required this.email,
    required this.noTelp,
    required this.nik,
    required this.namaLengkap,
    required this.profileImageUrl,
    required this.role,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] ?? 0,
        username: json['username'] ?? '',
        email: json['email'] ?? '',
        noTelp: json['no_telp'] ?? '',
        nik: json['nik'] ?? '',
        namaLengkap: json['nama_lengkap'] ?? '',
        profileImageUrl: json['profile_image_url'] ?? '',
        // Laravel kirim 'role', PHP lama kirim 'level' — support keduanya
        role: json['role'] ?? json['level'] ?? '',
      );
}
