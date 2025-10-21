import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:webcam_doc/pages/home_page.dart';

import '../bindings/documento_binding.dart';
import '../bindings/home_binding.dart';
import '../bindings/qr_code_scanner_binding.dart';
import '../pages/documento_page.dart';
import '../pages/qr_code_scanner.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue.shade800),
      ),
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: const HomePage(),
      ),
      initialRoute: '/home',
      getPages: [
        GetPage(
          name: '/home',
          page: () => const HomePage(),
          binding: HomeBinding(),
        ),
        GetPage(
          name: '/documento',
          page: () => const DocumentoPage(),
          binding: DocumentoBinding(),
        ),
        GetPage(
          name: '/qr-code-scanner',
          page: () => const QrScannerScreen(),
          binding: QrCodeScannerBinding(),
        )
      ],
    );
  }
}
