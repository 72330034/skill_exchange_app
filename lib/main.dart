import 'package:flutter/material.dart';
import 'home.dart'; // import the home page

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Skill Exchange',
      home: const HomeScreen(), // start from home page
    );
  }
}
