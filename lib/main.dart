import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/admin_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/booking_provider.dart';
import 'providers/services_provider.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()..loadSession()),
        ChangeNotifierProvider(create: (_) => ServicesProvider()..loadAll()),
        ChangeNotifierProvider(create: (_) => BookingProvider()),
        ChangeNotifierProvider(create: (_) => AdminProvider()),
      ],
      child: const IvBeautyApp(),
    ),
  );
}

class IvBeautyApp extends StatelessWidget {
  const IvBeautyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.watch<ServicesProvider>().services.length;

    return MaterialApp(
      title: 'IV beauty studio',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: Scaffold(
        body: Center(
          child: Text('Učitano usluga: $count', style: AppTheme.serif(size: 28)),
        ),
      ),
    );
  }
}
