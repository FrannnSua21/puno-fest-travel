enum AppRole {
  tourist('Turista'),
  organizer('Organizador de eventos'),
  business('Negocio turístico'),
  admin('Administrador');

  const AppRole(this.label);

  final String label;

  static AppRole fromValue(Object? value) => AppRole.values.firstWhere(
    (role) => role.name == value,
    orElse: () => AppRole.tourist,
  );
}

class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.phone,
    this.photoUrl,
  });

  final String uid;
  final String name;
  final String email;
  final AppRole role;
  final String? phone;
  final String? photoUrl;

  factory AppUser.fromMap(String uid, Map<String, dynamic> data) => AppUser(
    uid: uid,
    name: data['name'] as String? ?? 'Viajero',
    email: data['email'] as String? ?? '',
    role: AppRole.fromValue(data['role']),
    phone: data['phone'] as String?,
    photoUrl: data['photoUrl'] as String?,
  );
}
