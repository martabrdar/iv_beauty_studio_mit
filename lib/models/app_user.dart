/// Korisnik aplikacije (registrovani korisnik ili administrator).
class AppUser {
  final String id;
  final String name;
  final String email;
  final bool isAdmin;
  final String? token; // JWT token koji vraća backend pri prijavi

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.isAdmin = false,
    this.token,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: (json['_id'] ?? json['id']).toString(),
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      isAdmin: json['isAdmin'] ?? false,
      token: json['token'],
    );
  }

  Map<String, dynamic> toJson() => {
        '_id': id,
        'name': name,
        'email': email,
        'isAdmin': isAdmin,
        'token': token,
      };

  AppUser copyWith({String? name, String? email, String? token}) {
    return AppUser(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      isAdmin: isAdmin,
      token: token ?? this.token,
    );
  }
}
