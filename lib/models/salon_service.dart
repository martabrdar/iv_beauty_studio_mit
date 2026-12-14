/// Kategorije usluga koje salon nudi.
class ServiceCategory {
  ServiceCategory._();

  static const String manikir = 'Manikir';
  static const String pedikir = 'Pedikir';
  static const String sprayTan = 'Spray Tan';

  static const List<String> all = [manikir, pedikir, sprayTan];
}

/// Kozmetička usluga (tretman) iz ponude salona.
class SalonService {
  final String id;
  final String name;
  final String description;
  final int price; 
  final int durationMin; 
  final String category;
  final String imageUrl;
  final double rating;
  final int numReviews;
  final bool featured;

  const SalonService({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.durationMin,
    required this.category,
    this.imageUrl = '',
    this.rating = 0,
    this.numReviews = 0,
    this.featured = false,
  });

  factory SalonService.fromJson(Map<String, dynamic> json) {
    return SalonService(
      id: (json['_id'] ?? json['id']).toString(),
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: (json['price'] as num?)?.toInt() ?? 0,
      durationMin: (json['duration'] as num?)?.toInt() ?? 0,
      category: json['category'] ?? ServiceCategory.manikir,
      imageUrl: json['image'] ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      numReviews: (json['numReviews'] as num?)?.toInt() ?? 0,
      featured: json['featured'] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'description': description,
        'price': price,
        'duration': durationMin,
        'category': category,
        'image': imageUrl,
        'featured': featured,
      };

  SalonService copyWith({
    String? id,
    String? name,
    String? description,
    int? price,
    int? durationMin,
    String? category,
    String? imageUrl,
    double? rating,
    int? numReviews,
    bool? featured,
  }) {
    return SalonService(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      durationMin: durationMin ?? this.durationMin,
      category: category ?? this.category,
      imageUrl: imageUrl ?? this.imageUrl,
      rating: rating ?? this.rating,
      numReviews: numReviews ?? this.numReviews,
      featured: featured ?? this.featured,
    );
  }
}
