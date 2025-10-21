import 'dart:async';

import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../models/massege_model.dart';
import '../services/web_socket_service.dart';

class QrScannerController extends GetxController {
  final MobileScannerController cameraController = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    formats: [BarcodeFormat.qrCode],
  );
  final WebSocketService webSocketService = WebSocketService('qr_scanner');
  StreamSubscription? webSocketSubscription;

  @override
  void onInit() {
    super.onInit();
    _connectAndListen();
  }

  @override
  void onClose() {
    webSocketSubscription?.cancel();
    webSocketService.dispose();
    cameraController.dispose();
    super.onClose();
  }

  void _connectAndListen() {
    webSocketService.connect();
    print('aquiiiiii');
    webSocketSubscription = webSocketService.messages.listen((message) {
      if (message['event'] == 'CUSTOM_EVENT' && message['data'] == 'disconect') {
        Get.back();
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

  void _sendData(String data) {
    var message = MassegeModel(
      to: 'attendance_page',
      from: 'qr_scanner_screen',
      event: 'CUSTOM_EVENT',
      data: data,
    );
    webSocketService.sendMessage(message);
  }
}