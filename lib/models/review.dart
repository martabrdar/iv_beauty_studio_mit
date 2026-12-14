/// Recenzija koju prijavljeni korisnik ostavlja za uslugu.
class Review {
  final String id;
  final String serviceId;
  final String userId;
  final String userName;
  final int rating; // 1 – 5
  final String comment;
  final DateTime createdAt;

  const Review({
    required this.id,
    required this.serviceId,
    required this.userId,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: (json['_id'] ?? json['id']).toString(),
      serviceId: (json['service'] ?? '').toString(),
      userId: (json['user'] ?? '').toString(),
      userName: json['name'] ?? '',
      rating: (json['rating'] as num?)?.toInt() ?? 0,
      comment: json['comment'] ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'service': serviceId,
        'rating': rating,
        'comment': comment,
      };
}
