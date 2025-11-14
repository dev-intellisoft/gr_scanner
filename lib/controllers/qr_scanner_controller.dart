import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:webcam_doc/controllers/web_socket_controller.dart';

import '../models/massege_model.dart';
import '../services/web_socket_service.dart';

class QrScannerController extends GetxController {
  final MobileScannerController cameraController = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    formats: [BarcodeFormat.qrCode],
  );
  late final WebSocketController ws;
  StreamSubscription? webSocketSubscription;

  @override
  void onInit() {
    super.onInit();
    _connectAndListen();
  }

  @override
  void onClose() {
    webSocketSubscription?.cancel();
    ws.dispose();
    cameraController.dispose();
    super.onClose();
  }

  void _connectAndListen() {
    ws = Get.find<WebSocketController>();
    webSocketSubscription = ws.messages.listen((dynamic message) {
      if (message == null) return;

      try {
        List<Map<String, dynamic>> response = message;
        var data = response.firstWhere((element) => element.containsKey("to")
          && ((element.containsValue("CUSTOM_EVENT") || element.containsValue("CUSTOM_EVENT"))));
        if (data['event'] == 'CUSTOM_EVENT' && data['data'] == 'disconect') {
          Get.back();
        }
      } catch (e) {
        debugPrint('Erro ao processar a mensagem: $e');
      }
    });
  }

  void onQRCodeDetected(BarcodeCapture barcode) {
    cameraController.stop(); // Para a câmera para evitar múltiplas leituras
    final String? code = barcode.barcodes.first.rawValue;

    if (code != null) {
      _sendData(code);
      Future.delayed(const Duration(seconds: 1), () {
        Get.back();
      });
    }
  }

  void _sendData(String code) {
    var message = MassegeModel(
      to: 'GR_PAGE_ATTENDANCE',
      from: ws.deviceName,
      event: 'CUSTOM_EVENT',
      data: code,
    );
    ws.sendMessage(message);
  }
}