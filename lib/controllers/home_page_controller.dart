import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:webcam_doc/controllers/web_socket_controller.dart';

class HomePageController extends GetxController {
  late final WebSocketController ws;
  StreamSubscription? sub;

  @override
  void onInit() {
    super.onInit();
    ws = Get.find<WebSocketController>();
    _listenWebSocket();

    debugPrint("HomePageController ON INIT");
  }

  @override
  void onClose() {
    sub?.cancel();
    super.onClose();
  }

  void _listenWebSocket() {
    sub = ws.messages.listen((raw) {
      if (raw == null) return;

      /// CASO 1 — Servidor enviou vários eventos juntos
      if (raw is List) {
        for (var item in raw) {
          if (item is Map<String, dynamic>) {
            _process(item);
          }
        }
        return;
      }

      /// CASO 2 — Servidor enviou apenas um evento
      if (raw is Map<String, dynamic>) {
        _process(raw as Map<String, dynamic>);
      }
    });
  }

  void _process(Map<String, dynamic> event) {
    final device = ws.deviceName;

    // Se existe "to" e não é para mim → ignora
    if (event["to"] != null && event["to"] != device) {
      return;
    }

    final eventName = event["event"];
    if (eventName == null) return;

    debugPrint("Evento recebido na Home: $event");

    switch (eventName) {
      case "SCANNER-DOCUMENTO":
        ws.toSend = event["from"];
        _goToDocumentScanner();
        break;
      case "QR-CODE-SCAN":
        ws.toSend = event["from"];
        _goToQRScanner();
        break;
      case "ACTIVE_CLIENTS_UPDATE":
        debugPrint("Clientes ativos atualizados");
        break;
    }
  }

  void _goToDocumentScanner() {
    debugPrint(">>> Navegando para DOCUMENTO <<<");
    ws.messages.clear(); // limpar fila de eventos
    Get.toNamed('/documento');
  }

  void _goToQRScanner() {
    debugPrint(">>> Navegando para QR CODE <<<");
    ws.messages.clear(); // limpar fila de eventos
    Get.toNamed('/qr-code-scanner');
  }
}
