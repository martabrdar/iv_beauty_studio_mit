import 'package:flutter/foundation.dart';

import '../models/salon_service.dart';

/// Indeksi tabova u donjoj navigaciji.
class AppTab {
  AppTab._();

  static const int home = 0;
  static const int services = 1;
  static const int booking = 2;
  static const int profile = 3;
}

/// Prebacivanje između tabova iz bilo kog ekrana
/// (npr. dugme "Zakaži termin" na početnoj strani otvara tab za zakazivanje).
class NavigationProvider extends ChangeNotifier {
  int _currentTab = AppTab.home;
  SalonService? _pendingBookingService;

  int get currentTab => _currentTab;
  bool get hasPendingBookingService => _pendingBookingService != null;

  void setTab(int index) {
    if (index == _currentTab) return;
    _currentTab = index;
    notifyListeners();
  }

  /// Otvara zakazivanje sa već izabranom uslugom.
  void openBooking([SalonService? service]) {
    _pendingBookingService = service;
    _currentTab = AppTab.booking;
    notifyListeners();
  }

  /// Ekran za zakazivanje preuzima uslugu (jednom) i briše je.
  SalonService? takePendingBookingService() {
    final service = _pendingBookingService;
    _pendingBookingService = null;
    return service;
  }
}
