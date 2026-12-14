/// Status terminakoji se menja u toku procesa zakazivanja i nakon toga.
enum BookingStatus {
  zakazano('zakazano', 'Zakazan'),
  potvrdjeno('potvrdjeno', 'Potvrđen'),
  zavrseno('zavrseno', 'Završen'),
  otkazano('otkazano', 'Otkazan');

  const BookingStatus(this.value, this.label);

  final String value;
  final String label;

  static BookingStatus fromValue(String? value) {
    return BookingStatus.values.firstWhere(
      (s) => s.value == value,
      orElse: () => BookingStatus.zakazano,
    );
  }
}

/// Način plaćanja koji korisnik bira
enum PaymentMethod {
  paypal('paypal', 'PayPal'),
  uzivo('uzivo', 'Plaćanje uživo');

  const PaymentMethod(this.value, this.label);

  final String value;
  final String label;

  static PaymentMethod fromValue(String? value) {
    return PaymentMethod.values.firstWhere(
      (p) => p.value == value,
      orElse: () => PaymentMethod.uzivo,
    );
  }
}

/// Zakazani termin (rezervacija).
class Booking {
  final String id;
  final String userId;
  final String userName;
  final String serviceId;
  final String serviceName;
  final String technicianId;
  final String technicianName;
  final DateTime dateTime;
  final int price;
  final String note;
  final PaymentMethod paymentMethod;
  final bool isPaid;
  final BookingStatus status;

  const Booking({
    required this.id,
    required this.userId,
    required this.userName,
    required this.serviceId,
    required this.serviceName,
    required this.technicianId,
    required this.technicianName,
    required this.dateTime,
    required this.price,
    this.note = '',
    this.paymentMethod = PaymentMethod.uzivo,
    this.isPaid = false,
    this.status = BookingStatus.zakazano,
  });

  bool get isActive =>
      status == BookingStatus.zakazano || status == BookingStatus.potvrdjeno;

  /// Predstojeći termin: aktivan i u budućnosti.
  bool get isUpcoming => isActive && dateTime.isAfter(DateTime.now());

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: (json['_id'] ?? json['id']).toString(),
      userId: (json['user'] ?? '').toString(),
      userName: json['userName'] ?? '',
      serviceId: (json['service'] ?? '').toString(),
      serviceName: json['serviceName'] ?? '',
      technicianId: (json['technician'] ?? '').toString(),
      technicianName: json['technicianName'] ?? '',
      dateTime: DateTime.tryParse(json['date'] ?? '') ?? DateTime.now(),
      price: (json['price'] as num?)?.toInt() ?? 0,
      note: json['note'] ?? '',
      paymentMethod: PaymentMethod.fromValue(json['paymentMethod']),
      isPaid: json['isPaid'] ?? false,
      status: BookingStatus.fromValue(json['status']),
    );
  }

  Map<String, dynamic> toJson() => {
        'service': serviceId,
        'technician': technicianId,
        'date': dateTime.toIso8601String(),
        'note': note,
        'paymentMethod': paymentMethod.value,
        'isPaid': isPaid,
      };

  Booking copyWith({
    String? id,
    DateTime? dateTime,
    BookingStatus? status,
    bool? isPaid,
  }) {
    return Booking(
      id: id ?? this.id,
      userId: userId,
      userName: userName,
      serviceId: serviceId,
      serviceName: serviceName,
      technicianId: technicianId,
      technicianName: technicianName,
      dateTime: dateTime ?? this.dateTime,
      price: price,
      note: note,
      paymentMethod: paymentMethod,
      isPaid: isPaid ?? this.isPaid,
      status: status ?? this.status,
    );
  }
}
