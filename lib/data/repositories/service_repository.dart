import '../../models/review.dart';
import '../../models/salon_service.dart';
import '../../models/technician.dart';
import '../api_client.dart';
import '../api_config.dart';
import '../mock_database.dart';

/// Usluge, tehničari i recenzije (CRUD nad uslugama je za administratora).
class ServiceRepository {
  ServiceRepository({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;
  final MockDatabase _db = MockDatabase.instance;

  // Usluge

  Future<List<SalonService>> getServices() async {
    if (!ApiConfig.useMockData) {
      final data = await _client.get(ApiConfig.services) as List;
      return data.map((e) => SalonService.fromJson(e)).toList();
    }
    await _db.delay();
    return List.of(_db.services);
  }

  Future<SalonService> createService(SalonService service) async {
    if (!ApiConfig.useMockData) {
      final data = await _client.post(ApiConfig.services, service.toJson());
      return SalonService.fromJson(data);
    }
    await _db.delay();
    final created = service.copyWith(id: _db.newId());
    _db.services.add(created);
    return created;
  }

  Future<SalonService> updateService(SalonService service) async {
    if (!ApiConfig.useMockData) {
      final data = await _client.put(ApiConfig.service(service.id), service.toJson());
      return SalonService.fromJson(data);
    }
    await _db.delay();
    final index = _db.services.indexWhere((s) => s.id == service.id);
    if (index == -1) throw const ApiException('Usluga nije pronađena.');
    _db.services[index] = service;
    return service;
  }

  Future<void> deleteService(String id) async {
    if (!ApiConfig.useMockData) {
      await _client.delete(ApiConfig.service(id));
      return;
    }
    await _db.delay();
    _db.services.removeWhere((s) => s.id == id);
  }

  // Tehničari

  Future<List<Technician>> getTechnicians() async {
    if (!ApiConfig.useMockData) {
      final data = await _client.get(ApiConfig.technicians) as List;
      return data.map((e) => Technician.fromJson(e)).toList();
    }
    await _db.delay(200);
    return List.of(_db.technicians);
  }

  // Recenzije

  Future<List<Review>> getReviews(String serviceId) async {
    if (!ApiConfig.useMockData) {
      final data = await _client.get(ApiConfig.reviews(serviceId)) as List;
      return data.map((e) => Review.fromJson(e)).toList();
    }
    await _db.delay(300);
    final list = _db.reviews.where((r) => r.serviceId == serviceId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Future<Review> addReview(Review review) async {
    if (!ApiConfig.useMockData) {
      final data = await _client.post(ApiConfig.reviews(review.serviceId), review.toJson());
      return Review.fromJson(data);
    }
    await _db.delay();
    final exists = _db.reviews
        .any((r) => r.serviceId == review.serviceId && r.userId == review.userId);
    if (exists) {
      throw const ApiException('Već ste ostavili recenziju za ovu uslugu.');
    }
    final created = Review(
      id: _db.newId(),
      serviceId: review.serviceId,
      userId: review.userId,
      userName: review.userName,
      rating: review.rating,
      comment: review.comment,
      createdAt: DateTime.now(),
    );
    _db.reviews.add(created);
    _recalculateRating(review.serviceId);
    return created;
  }

  Future<void> deleteReview(Review review) async {
    if (!ApiConfig.useMockData) {
      await _client.delete(ApiConfig.review(review.id));
      return;
    }
    await _db.delay();
    _db.reviews.removeWhere((r) => r.id == review.id);
    _recalculateRating(review.serviceId);
  }

  /// Backend sam računa prosečnu ocenu; ovde to radimo ručno za mock podatke.
  void _recalculateRating(String serviceId) {
    final list = _db.reviews.where((r) => r.serviceId == serviceId).toList();
    final index = _db.services.indexWhere((s) => s.id == serviceId);
    if (index == -1) return;
    final avg = list.isEmpty
        ? 0.0
        : list.map((r) => r.rating).reduce((a, b) => a + b) / list.length;
    _db.services[index] = _db.services[index].copyWith(rating: avg, numReviews: list.length);
  }
}
