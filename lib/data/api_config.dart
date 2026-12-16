/// Konfiguracija komunikacije sa backend-om (Node.js + Express, port 5000).
///
/// Dok backend za mobilnu aplikaciju nije povezan, [useMockData] je
/// `true` i repozitorijumi koriste privremene podatke iz [MockDatabase].
/// Za povezivanje sa serverom dovoljno je postaviti [useMockData] na `false`.
class ApiConfig {
  ApiConfig._();

  static const bool useMockData = true;

  /// 10.0.2.2 je adresa računara (localhost) iz Android emulatora.
  static const String baseUrl = 'http://10.0.2.2:5000';

  static const Duration timeout = Duration(seconds: 10);

  // Korisnici
  static const String login = '/api/users/login';
  static const String register = '/api/users/register';
  static const String profile = '/api/users/profile';

  // Usluge i tehničari
  static const String services = '/api/services';
  static String service(String id) => '/api/services/$id';
  static const String technicians = '/api/technicians';

  // Termini
  static const String bookings = '/api/bookings';
  static const String myBookings = '/api/bookings/my';
  static String booking(String id) => '/api/bookings/$id';
  static String cancelBooking(String id) => '/api/bookings/$id/cancel';
  static String bookingStatus(String id) => '/api/bookings/$id/status';
  static String busyTimes(String technicianId, DateTime day, {String? ignoreBookingId}) =>
      '/api/bookings/busy?technician=$technicianId'
      '&date=${day.toIso8601String().substring(0, 10)}'
      '${ignoreBookingId != null ? '&ignore=$ignoreBookingId' : ''}';

  // Recenzije
  static String reviews(String serviceId) => '/api/reviews/$serviceId';
  static String review(String reviewId) => '/api/reviews/item/$reviewId';

  // Administracija
  static const String adminUsers = '/api/admin/users';
  static String adminUser(String id) => '/api/admin/users/$id';
}
