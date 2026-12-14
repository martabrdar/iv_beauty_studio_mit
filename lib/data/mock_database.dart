import '../models/app_user.dart';
import '../models/booking.dart';
import '../models/review.dart';
import '../models/salon_service.dart';
import '../models/technician.dart';

/// PRIVREMENI izvor podataka dok se ne poveže backend
///
/// Ima istu ulogu kao `products_list.js` u veb aplikaciji: omogućava da ceo
/// frontend radi i da se testiraju svi tokovi.
class MockDatabase {
  MockDatabase._() {
    _seedBookings();
  }

  static final MockDatabase instance = MockDatabase._();

  /// Simulira kašnjenje mreže, da bi se videli loading indikatori.
  Future<void> delay([int ms = 400]) => Future.delayed(Duration(milliseconds: ms));

  String newId() => DateTime.now().microsecondsSinceEpoch.toString();

  final List<Technician> technicians = const [
    Technician(
      id: 't1',
      name: 'Ivana',
      bio: 'Specijalista za nail art i spray tan.',
      categories: [ServiceCategory.manikir, ServiceCategory.sprayTan],
    ),
    Technician(
      id: 't2',
      name: 'Olga',
      bio: 'Pedikir i manikir sa više od 6 godina iskustva.',
      categories: [ServiceCategory.pedikir, ServiceCategory.manikir],
    ),
  ];

  final List<SalonService> services = [
    const SalonService(
      id: 's1',
      name: 'Klasičan manikir',
      description: 'Oblikovanje noktiju, sređivanje zanoktica i nanošenje običnog laka po izboru.',
      price: 1500,
      durationMin: 45,
      category: ServiceCategory.manikir,
      rating: 4.8,
      numReviews: 2,
      featured: true,
    ),
    const SalonService(
      id: 's2',
      name: 'Gel lak',
      description: 'Trajni gel lak koji zadržava sjaj do tri nedelje, uz pripremu nokta.',
      price: 2500,
      durationMin: 60,
      category: ServiceCategory.manikir,
      rating: 5,
      numReviews: 1,
      featured: true,
    ),
    const SalonService(
      id: 's3',
      name: 'Izlivanje noktiju gelom',
      description: 'Nadogradnja i izlivanje noktiju gelom, oblik i dužina po želji.',
      price: 3500,
      durationMin: 90,
      category: ServiceCategory.manikir,
    ),
    const SalonService(
      id: 's4',
      name: 'Klasičan pedikir',
      description: 'Kupka za stopala, sređivanje noktiju i zanoktica, piling i hidratacija.',
      price: 2000,
      durationMin: 60,
      category: ServiceCategory.pedikir,
      rating: 4.5,
      numReviews: 1,
      featured: true,
    ),
    const SalonService(
      id: 's5',
      name: 'Spa pedikir',
      description: 'Pedikir uz masku za stopala, masažu i prirodne preparate.',
      price: 2800,
      durationMin: 75,
      category: ServiceCategory.pedikir,
    ),
    const SalonService(
      id: 's6',
      name: 'Pedikir sa gel lakom',
      description: 'Klasičan pedikir završen trajnim gel lakom.',
      price: 3000,
      durationMin: 75,
      category: ServiceCategory.pedikir,
    ),
    const SalonService(
      id: 's7',
      name: 'Spray tan – celo telo',
      description: 'Ravnomeran, prirodan ten za celo telo bez izlaganja suncu.',
      price: 3000,
      durationMin: 30,
      category: ServiceCategory.sprayTan,
      rating: 4.9,
      numReviews: 1,
      featured: true,
    ),
    const SalonService(
      id: 's8',
      name: 'Spray tan – delimično',
      description: 'Spray tan za noge ili gornji deo tela.',
      price: 1800,
      durationMin: 20,
      category: ServiceCategory.sprayTan,
    ),
  ];

  final List<AppUser> users = [
    const AppUser(id: 'u0', name: 'Administrator', email: 'admin@ivbeauty.rs', isAdmin: true),
    const AppUser(id: 'u1', name: 'Marija Petrović', email: 'marija@gmail.com'),
    const AppUser(id: 'u2', name: 'Jelena Jovanović', email: 'jelena@gmail.com'),
  ];

  /// Lozinke po email adresi (na backend-u se čuvaju hashirane – bcrypt).
  final Map<String, String> passwords = {
    'admin@ivbeauty.rs': 'Admin123!',
    'marija@gmail.com': 'Marija123!',
    'jelena@gmail.com': 'Jelena123!',
  };

  final List<Review> reviews = [
    Review(
      id: 'r1',
      serviceId: 's1',
      userId: 'u1',
      userName: 'Marija Petrović',
      rating: 5,
      comment: 'Ivana je fantastična, nokti izgledaju savršeno!',
      createdAt: DateTime(2026, 11, 20),
    ),
    Review(
      id: 'r2',
      serviceId: 's1',
      userId: 'u2',
      userName: 'Jelena Jovanović',
      rating: 5,
      comment: 'Prijatan ambijent i brza usluga.',
      createdAt: DateTime(2026, 11, 28),
    ),
    Review(
      id: 'r3',
      serviceId: 's2',
      userId: 'u2',
      userName: 'Jelena Jovanović',
      rating: 5,
      comment: 'Gel lak traje tri nedelje, preporuka!',
      createdAt: DateTime(2026, 12, 2),
    ),
    Review(
      id: 'r4',
      serviceId: 's4',
      userId: 'u1',
      userName: 'Marija Petrović',
      rating: 4,
      comment: 'Odličan pedikir, samo sam malo čekala.',
      createdAt: DateTime(2026, 12, 5),
    ),
    Review(
      id: 'r5',
      serviceId: 's7',
      userId: 'u2',
      userName: 'Jelena Jovanović',
      rating: 5,
      comment: 'Ten izgleda potpuno prirodno.',
      createdAt: DateTime(2026, 12, 8),
    ),
  ];

  final List<Booking> bookings = [];

  /// Termini se prave relativno u odnosu na današnji dan, da bi uvek
  /// postojali i prošli i predstojeći termini.
  void _seedBookings() {
    final today = DateTime.now();
    DateTime at(int dayOffset, int hour) =>
        DateTime(today.year, today.month, today.day + dayOffset, hour);

    bookings.addAll([
      Booking(
        id: 'b1',
        userId: 'u1',
        userName: 'Marija Petrović',
        serviceId: 's1',
        serviceName: 'Klasičan manikir',
        technicianId: 't1',
        technicianName: 'Ivana',
        dateTime: at(-12, 10),
        price: 1500,
        status: BookingStatus.zavrseno,
        isPaid: true,
      ),
      Booking(
        id: 'b2',
        userId: 'u1',
        userName: 'Marija Petrović',
        serviceId: 's4',
        serviceName: 'Klasičan pedikir',
        technicianId: 't2',
        technicianName: 'Olga',
        dateTime: at(3, 12),
        price: 2000,
        note: 'Molim bez jakih mirisa.',
        status: BookingStatus.potvrdjeno,
      ),
      Booking(
        id: 'b3',
        userId: 'u2',
        userName: 'Jelena Jovanović',
        serviceId: 's2',
        serviceName: 'Gel lak',
        technicianId: 't1',
        technicianName: 'Ivana',
        dateTime: at(1, 11),
        price: 2500,
        paymentMethod: PaymentMethod.paypal,
        isPaid: true,
      ),
      Booking(
        id: 'b4',
        userId: 'u2',
        userName: 'Jelena Jovanović',
        serviceId: 's7',
        serviceName: 'Spray tan – celo telo',
        technicianId: 't1',
        technicianName: 'Ivana',
        dateTime: at(0, 17),
        price: 3000,
      ),
    ]);
  }
}
