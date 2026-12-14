import 'package:flutter/material.dart';

void main() {
  runApp(const IvBeautyApp());
}

class IvBeautyApp extends StatelessWidget {
  const IvBeautyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'IV beauty studio',
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(child: Text('IV beauty studio')),
      ),
    );
  }
}
