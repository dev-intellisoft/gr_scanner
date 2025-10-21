import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:webcam_doc/services/web_socket_service.dart';

class HomePageController extends GetxController {
  final WebSocketService webSocketService = WebSocketService('home_page');
  StreamSubscription? webSocketSubscription;

  @override
  void onInit() {
    super.onInit();
    _connectAndListen();
  }

  void _connectAndListen() {
    webSocketService.connect();
    webSocketSubscription = webSocketService.messages.listen((dynamic message) {
      if (message == null) return;
      try {
        Map<String, dynamic> response;
        if (message is String) {
          response = jsonDecode(message);
        } else if (message is Map) {
          response = Map<String, dynamic>.from(message);
        } else {
          debugPrint('Mensagem inválida recebida: $message');
          return;
        }
        final String? event = response['event'];
        if (event == 'QR-CODE-SCAN') {
          Get.toNamed('/qr-code-scanner');
        } else if (event == 'SCANNER-DOCUMENTO') {
          Get.toNamed('/documento');
        }
      } catch (e) {
        debugPrint('Erro ao processar a mensagem: $e');
      }
    });
  }

  // Métodos para navegação manual (acionados pelos botões)
  void goToDocumentoPage() {
    Get.toNamed('/documento');
  }

  void goToQrScannerPage() {
    Get.toNamed('/qr-code-scanner');
  }

  // chamado quando o controller é removido da memória
  @override
  void onClose() {
    webSocketSubscription?.cancel(); // Cancela a inscrição para evitar memory leaks
    webSocketService.disconnect(); // Desconecta o WebSocket
    super.onClose();
  }
}
