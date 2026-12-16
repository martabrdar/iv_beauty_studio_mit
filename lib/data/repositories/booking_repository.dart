import '../../models/booking.dart';
import '../../models/time_range.dart';
import '../../utils/formatters.dart';
import '../api_client.dart';
import '../api_config.dart';
import '../mock_database.dart';

/// Kreiranje, pregled, izmena i otkazivanje termina.
class BookingRepository {
  BookingRepository({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;
  final MockDatabase _db = MockDatabase.instance;

  List<Booking> _parse(dynamic data) =>
      (data as List).map((e) => Booking.fromJson(e)).toList();

  Future<List<Booking>> getMyBookings(String userId) async {
    if (!ApiConfig.useMockData) {
      return _parse(await _client.get(ApiConfig.myBookings));
    }
    await _db.delay();
    return _db.bookings.where((b) => b.userId == userId).toList();
  }

  /// Svi termini – samo za administratora.
  Future<List<Booking>> getAllBookings() async {
    if (!ApiConfig.useMockData) {
      return _parse(await _client.get(ApiConfig.bookings));
    }
    await _db.delay();
    return List.of(_db.bookings);
  }

  /// Zauzeto vreme tehničarke za izabrani dan (od – do, prema trajanju usluge).
  /// [ignoreBookingId] se koristi pri izmeni termina, da se ne računa sopstveni termin.
  Future<List<TimeRange>> getBusyTimes(
    String technicianId,
    DateTime day, {
    String? ignoreBookingId,
  }) async {
    if (!ApiConfig.useMockData) {
      final data = await _client.get(
        ApiConfig.busyTimes(technicianId, day, ignoreBookingId: ignoreBookingId),
      ) as List;
      return data.map((e) => TimeRange.fromJson(e)).toList();
    }
    await _db.delay(250);
    return _db.bookings
        .where((b) =>
            b.id != ignoreBookingId &&
            b.technicianId == technicianId &&
            b.isActive &&
            Formatters.isSameDay(b.dateTime, day))
        .map((b) => TimeRange(b.dateTime, b.endTime))
        .toList();
  }

  Future<Booking> createBooking(Booking booking) async {
    if (!ApiConfig.useMockData) {
      return Booking.fromJson(await _client.post(ApiConfig.bookings, booking.toJson()));
    }
    await _db.delay(600);
    _ensureSlotFree(booking.technicianId, booking.dateTime, booking.durationMin);
    final created = booking.copyWith(id: _db.newId());
    _db.bookings.add(created);
    return created;
  }

  Future<Booking> cancelBooking(String id) async {
    if (!ApiConfig.useMockData) {
      return Booking.fromJson(await _client.put(ApiConfig.cancelBooking(id)));
    }
    return _update(id, (b) => b.copyWith(status: BookingStatus.otkazano));
  }

  /// Izmena termina – korisnik bira novi datum i vreme.
  Future<Booking> rescheduleBooking(String id, DateTime newDateTime) async {
    if (!ApiConfig.useMockData) {
      return Booking.fromJson(
        await _client.put(ApiConfig.booking(id), {'date': newDateTime.toIso8601String()}),
      );
    }
    final current = _db.bookings.firstWhere((b) => b.id == id);
    _ensureSlotFree(current.technicianId, newDateTime, current.durationMin, ignoreId: id);
    return _update(id, (b) => b.copyWith(dateTime: newDateTime, status: BookingStatus.zakazano));
  }

  /// Administrator menja status (potvrđen, završen, otkazan).
  Future<Booking> updateStatus(String id, BookingStatus status) async {
    if (!ApiConfig.useMockData) {
      return Booking.fromJson(
        await _client.put(ApiConfig.bookingStatus(id), {'status': status.value}),
      );
    }
    return _update(id, (b) => b.copyWith(status: status));
  }

  // ---------- pomoćne metode za mock ----------

  Future<Booking> _update(String id, Booking Function(Booking) change) async {
    await _db.delay();
    final index = _db.bookings.indexWhere((b) => b.id == id);
    if (index == -1) throw const ApiException('Termin nije pronađen.');
    final updated = change(_db.bookings[index]);
    _db.bookings[index] = updated;
    return updated;
  }

  /// Sprečava preklapanje termina iste tehničarke (uzima u obzir trajanje usluge).
  void _ensureSlotFree(
    String technicianId,
    DateTime start,
    int durationMin, {
    String? ignoreId,
  }) {
    final end = start.add(Duration(minutes: durationMin));
    final taken = _db.bookings.any((b) =>
        b.id != ignoreId &&
        b.technicianId == technicianId &&
        b.isActive &&
        TimeRange(b.dateTime, b.endTime).overlaps(start, end));
    if (taken) {
      throw const ApiException('Izabrani termin je u međuvremenu zauzet. Izaberite drugi.');
    }
  }
}
