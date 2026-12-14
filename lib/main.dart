import 'package:flutter/material.dart';

import 'theme/app_theme.dart';

void main() {
  runApp(const IvBeautyApp());
}

class IvBeautyApp extends StatelessWidget {
  const IvBeautyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'IV beauty studio',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: Scaffold(
        body: Center(
          child: Text('IV beauty studio', style: AppTheme.serif(size: 32)),
        ),
      ),
    );
  }
}
