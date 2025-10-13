import 'package:flutter/material.dart';
import 'package:webcam_doc/pages/documento_page.dart';
import 'package:webcam_doc/pages/home_page.dart';
import 'package:webcam_doc/pages/qr_scanner_screen.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue.shade800),
      ),
      home: Scaffold(
        body: const HomePage(),
      ),
    );
  }
}
