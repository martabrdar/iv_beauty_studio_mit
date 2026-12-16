import 'package:flutter/foundation.dart';

import '../data/repositories/booking_repository.dart';
import '../models/booking.dart';
import '../models/time_range.dart';
import '../utils/formatters.dart';

/// Termini prijavljenog korisnika i (za administratora) svi termini salona.
class BookingProvider extends ChangeNotifier {
  BookingProvider({BookingRepository? repository})
      : _repository = repository ?? BookingRepository();

  final BookingRepository _repository;

  List<Booking> _myBookings = [];
  List<Booking> _allBookings = [];
  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<Booking> get allBookings => _allBookings;

  /// Predstojeći termini, od najbližeg.
  List<Booking> get upcoming => _myBookings.where((b) => b.isUpcoming).toList()
    ..sort((a, b) => a.dateTime.compareTo(b.dateTime));

  /// Prošli i otkazani termini, od najnovijeg.
  List<Booking> get past => _myBookings.where((b) => !b.isUpcoming).toList()
    ..sort((a, b) => b.dateTime.compareTo(a.dateTime));

  // ---------- statistika za admin dashboard ----------

  int get totalCount => _allBookings.length;

  int get todayCount => _allBookings
      .where((b) => b.isActive && Formatters.isSameDay(b.dateTime, DateTime.now()))
      .length;

  int get activeCount => _allBookings.where((b) => b.isUpcoming).length;

  int get revenue => _allBookings
      .where((b) => b.status != BookingStatus.otkazano)
      .fold(0, (sum, b) => sum + b.price);

  List<Booking> get recentBookings => List.of(_allBookings)
    ..sort((a, b) => b.dateTime.compareTo(a.dateTime));

  // ---------- učitavanje ----------

  Future<void> loadMyBookings(String userId) {
    return _load(() async => _myBookings = await _repository.getMyBookings(userId));
  }

  Future<void> loadAllBookings() {
    return _load(() async => _allBookings = await _repository.getAllBookings());
  }

  Future<List<TimeRange>> busyTimes(
    String technicianId,
    DateTime day, {
    String? ignoreBookingId,
  }) {
    return _repository.getBusyTimes(technicianId, day, ignoreBookingId: ignoreBookingId);
  }

  // ---------- akcije ----------

  Future<Booking> createBooking(Booking booking) async {
    final created = await _repository.createBooking(booking);
    _myBookings = [..._myBookings, created];
    notifyListeners();
    return created;
  }

  Future<void> cancelBooking(String id) async {
    _replace(await _repository.cancelBooking(id));
  }

  Future<void> rescheduleBooking(String id, DateTime newDateTime) async {
    _replace(await _repository.rescheduleBooking(id, newDateTime));
  }

  Future<void> updateStatus(String id, BookingStatus status) async {
    _replace(await _repository.updateStatus(id, status));
  }

  /// Poziva se pri odjavi.
  void clear() {
    _myBookings = [];
    _allBookings = [];
    notifyListeners();
  }

  void _replace(Booking updated) {
    _myBookings = _myBookings.map((b) => b.id == updated.id ? updated : b).toList();
    _allBookings = _allBookings.map((b) => b.id == updated.id ? updated : b).toList();
    notifyListeners();
  }

  Future<void> _load(Future<void> Function() action) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await action();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
