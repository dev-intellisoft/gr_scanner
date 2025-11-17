import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:webcam_doc/bindings/documento_binding.dart';
import 'package:webcam_doc/bindings/home_binding.dart';
import 'package:webcam_doc/bindings/qr_code_scanner_binding.dart';
import 'package:webcam_doc/pages/documento_page.dart';
import 'package:webcam_doc/pages/home_page.dart';
import 'package:webcam_doc/pages/qr_code_scanner.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue.shade800),
      ),
      debugShowCheckedModeBanner: false,
      initialRoute: '/home',
      getPages: [
        GetPage(
          name: '/home',
          page: () => HomePage(),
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
        ),
      ],
    );
  }
}
