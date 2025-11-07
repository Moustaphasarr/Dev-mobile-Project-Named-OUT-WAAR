import 'package:flutter/material.dart';
import 'package:outwarr/accueil/accueil.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) { 
    return MaterialApp(
      debugShowCheckedModeBanner: false, 
      title: "OUT_WAAR",
      home: HomePage(),
    );
  }
}

