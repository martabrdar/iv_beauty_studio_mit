import 'package:flutter/material.dart';

import '../screens/login_screen.dart';
import '../screens/main_shell.dart';
import '../screens/register_screen.dart';
import '../screens/service_detail_screen.dart';

/// Nazivi ruta i mesto za kreiranje ekrana 
/// Tabovi (Početna, Usluge, Zakaži, Profil) su unutar [MainShell],
/// a ostali ekrani se otvaraju preko njih.
class AppRoutes {
  AppRoutes._();

  static const String shell = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String serviceDetail = '/service';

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
      case shell:
      default:
        return MaterialPageRoute(builder: (_) => const MainShell(), settings: settings);
    }
  }
}
