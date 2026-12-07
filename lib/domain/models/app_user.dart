/// Peran pengguna aplikasi sesuai batasan hak akses pada proposal LaundryFlow.
enum UserRole {
  owner('owner', 'Owner'),
  cashier('cashier', 'Kasir');

  const UserRole(this.wireValue, this.label);

  final String wireValue;
  final String label;

  static UserRole fromWire(String value) {
    return value == 'owner' ? UserRole.owner : UserRole.cashier;
  }
}

/// Akun pengguna terautentikasi (Pemilik/Admin atau Kasir).
class AppUser {
  const AppUser({
    required this.id,
    required this.username,
    required this.fullName,
    required this.role,
  });

  final int id;
  final String username;
  final String fullName;
  final UserRole role;

  bool get isOwner => role == UserRole.owner;

  factory AppUser.fromMap(Map<Object?, Object?> map) {
    return AppUser(
      id: (map['id'] as num).toInt(),
      username: (map['username'] ?? '').toString(),
      fullName: (map['full_name'] ?? '').toString(),
      role: UserRole.fromWire((map['role'] ?? 'cashier').toString()),
    );
  }
}
