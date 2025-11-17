import 'dart:async';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:webcam_doc/controllers/web_socket_controller.dart';
import 'package:webcam_doc/models/massege_model.dart';

class QrScannerController extends GetxController {
  final MobileScannerController cameraController = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    formats: [BarcodeFormat.qrCode],
  );

  late final WebSocketController ws;
  StreamSubscription? sub;

  @override
  void onInit() {
    super.onInit();
    ws = Get.find<WebSocketController>();
    _listenWebSocket();
  }

  @override
  void onClose() {
    sub?.cancel();
    cameraController.dispose();
    super.onClose();
  }

  void _listenWebSocket() {
    sub = ws.messages.listen((raw) {

      if (raw is List) {
        for (var item in raw) {
          if (item is Map<String, dynamic>) _process(item);
        }
        return;
      }

      if (raw is Map<String, dynamic>) {
        _process(raw as Map<String, dynamic>);
      }
    });
  }

  void _process(Map<String, dynamic> event) {
    if (event['event'] == 'CUSTOM_EVENT' &&
        event['data'] == 'disconect' &&
        event['to'] == ws.deviceName)
    {
      Get.back();
    }
  }

  void onQRCodeDetected(BarcodeCapture barcode) {
    cameraController.stop();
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