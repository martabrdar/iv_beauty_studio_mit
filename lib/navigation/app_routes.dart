import 'package:flutter/material.dart';

import '../models/salon_service.dart';
import '../screens/admin/admin_dashboard_screen.dart';
import '../screens/admin/admin_services_screen.dart';
import '../screens/admin/admin_users_screen.dart';
import '../screens/admin/service_form_screen.dart';
import '../screens/login_screen.dart';
import '../screens/main_shell.dart';
import '../screens/register_screen.dart';
import '../screens/service_detail_screen.dart';

/// Nazivi ruta i centralno mesto za kreiranje ekrana (onGenerateRoute).
/// Tabovi (Početna, Usluge, Zakaži, Profil) su unutar [MainShell],
/// a ostali ekrani se otvaraju preko njih.
class AppRoutes {
  AppRoutes._();

  static const String shell = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String serviceDetail = '/service';
  static const String adminDashboard = '/admin';
  static const String adminServices = '/admin/services';
  static const String serviceForm = '/admin/services/form';
  static const String adminUsers = '/admin/users';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return MaterialPageRoute<bool>(builder: (_) => const LoginScreen(), settings: settings);
      case register:
        return MaterialPageRoute<bool>(builder: (_) => const RegisterScreen(), settings: settings);
      case serviceDetail:
        final serviceId = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => ServiceDetailScreen(serviceId: serviceId),
          settings: settings,
        );
      case adminDashboard:
        return MaterialPageRoute(builder: (_) => const AdminDashboardScreen(), settings: settings);
      case adminServices:
        return MaterialPageRoute(builder: (_) => const AdminServicesScreen(), settings: settings);
      case serviceForm:
        final service = settings.arguments as SalonService?;
        return MaterialPageRoute(
          builder: (_) => ServiceFormScreen(service: service),
          settings: settings,
        );
      case adminUsers:
        return MaterialPageRoute(builder: (_) => const AdminUsersScreen(), settings: settings);
      case shell:
      default:
        return MaterialPageRoute(builder: (_) => const MainShell(), settings: settings);
    }
  }
}
