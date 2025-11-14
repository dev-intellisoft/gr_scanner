import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:webcam_doc/controllers/web_socket_controller.dart';

class HomePageController extends GetxController {
  late final WebSocketController ws;
  StreamSubscription? webSocketSubscription;

  @override
  void onInit() {
    super.onInit();
    _connectAndListen();
  }

  void _connectAndListen() {
    ws = Get.find<WebSocketController>();
    webSocketSubscription = ws.messages.listen((dynamic message) {
      if (message == null) return;
      try {
        List<Map<String, dynamic>> response = message;
        var data = response.firstWhere((element) => element.containsKey("to") &&
          (element.containsValue("QR-CODE-SCAN") || element.containsValue("SCANNER-DOCUMENTO")));
        print(data);
        final String? event = data['event'];
        if (event == 'QR-CODE-SCAN') {
          ws.messages.clear();
          Get.toNamed('/qr-code-scanner');
        } else if (event == 'SCANNER-DOCUMENTO') {
          ws.messages.clear();
          Get.toNamed('/documento');
        }
      } catch (e) {
        debugPrint('Erro ao processar a mensagem: $e');
      }
    });
  }

  void goToDocumentoPage() {
    Get.toNamed('/documento');
  }

  void goToQrScannerPage() {
    Get.toNamed('/qr-code-scanner');
  }

  @override
  void onClose() {
    webSocketSubscription?.cancel();
    super.onClose();
  }
}
