import 'package:flutter/foundation.dart';

import '../data/repositories/service_repository.dart';
import '../models/review.dart';
import '../models/salon_service.dart';
import '../models/technician.dart';

/// Lista usluga, filter po kategoriji, tehničari i recenzije.
class ServicesProvider extends ChangeNotifier {
  ServicesProvider({ServiceRepository? repository})
      : _repository = repository ?? ServiceRepository();

  static const String allCategories = 'Sve';

  final ServiceRepository _repository;

  List<SalonService> _services = [];
  List<Technician> _technicians = [];
  final Map<String, List<Review>> _reviews = {};

  bool _isLoading = false;
  String? _error;
  String _selectedCategory = allCategories;

  List<SalonService> get services => _services;
  List<Technician> get technicians => _technicians;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get selectedCategory => _selectedCategory;

  /// Filter radi lokalno, bez poziva ka serveru
  List<SalonService> get filteredServices {
    if (_selectedCategory == allCategories) return _services;
    return _services.where((s) => s.category == _selectedCategory).toList();
  }

  /// Sve usluge označene kao istaknute (admin ih bira u formi za uslugu).
  List<SalonService> get featuredServices =>
      _services.where((s) => s.featured).toList();

  SalonService? serviceById(String id) =>
      _services.where((s) => s.id == id).firstOrNull;

  /// Samo tehničari koji obavljaju datu kategoriju usluge.
  List<Technician> techniciansFor(String category) =>
      _technicians.where((t) => t.canPerform(category)).toList();

  List<Review> reviewsFor(String serviceId) => _reviews[serviceId] ?? const [];

  void selectCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  Future<void> loadAll() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _repository.getServices(),
        _repository.getTechnicians(),
      ]);
      _services = results[0] as List<SalonService>;
      _technicians = results[1] as List<Technician>;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Recenzije

  Future<void> loadReviews(String serviceId) async {
    _reviews[serviceId] = await _repository.getReviews(serviceId);
    notifyListeners();
  }

  Future<void> addReview(Review review) async {
    await _repository.addReview(review);
    await _refreshAfterReviewChange(review.serviceId);
  }

  Future<void> deleteReview(Review review) async {
    await _repository.deleteReview(review);
    await _refreshAfterReviewChange(review.serviceId);
  }

  Future<void> _refreshAfterReviewChange(String serviceId) async {
    _services = await _repository.getServices(); // osvežava prosečnu ocenu
    await loadReviews(serviceId);
  }

  // CRUD za administratora

  Future<void> createService(SalonService service) async {
    final created = await _repository.createService(service);
    _services = [..._services, created];
    notifyListeners();
  }

  Future<void> updateService(SalonService service) async {
    final updated = await _repository.updateService(service);
    _services = _services.map((s) => s.id == updated.id ? updated : s).toList();
    notifyListeners();
  }

  Future<void> deleteService(String id) async {
    await _repository.deleteService(id);
    _services = _services.where((s) => s.id != id).toList();
    notifyListeners();
  }
}
