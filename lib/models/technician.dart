/// Tehničar koji radi u salonu – Ivana i Olga.
class Technician {
  final String id;
  final String name;
  final String bio;
  final List<String> categories; // kategorije usluga koje obavlja

  const Technician({
    required this.id,
    required this.name,
    required this.categories,
    this.bio = '',
  });

  bool canPerform(String category) => categories.contains(category);

  factory Technician.fromJson(Map<String, dynamic> json) {
    return Technician(
      id: (json['_id'] ?? json['id']).toString(),
      name: json['name'] ?? '',
      bio: json['bio'] ?? '',
      categories: List<String>.from(json['categories'] ?? const []),
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'bio': bio,
        'categories': categories,
      };
}
