import 'package:flutter/material.dart';

import '../screens/main_shell.dart';

/// Nazivi ruta i centralno mesto za kreiranje ekrana
/// Tabovi (Početna, Usluge, Zakaži, Profil) su unutar [MainShell],
/// a ostali ekrani se otvaraju preko njih.
class AppRoutes {
  AppRoutes._();

  static const String shell = '/';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case shell:
      default:
        return MaterialPageRoute(builder: (_) => const MainShell(), settings: settings);
    }
  }
}
