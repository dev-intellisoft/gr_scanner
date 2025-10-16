import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:webcam_doc/models/massege_model.dart';
import 'package:webcam_doc/services/web_socket_service.dart';
import 'package:webcam_doc/widgets/StatusConectionWithWebSocket.dart';

class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  final WebSocketService _webSocketService = WebSocketService('qr_scanner');
  StreamSubscription? _webSocketSubscription;

  final MobileScannerController cameraController = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    formats: [BarcodeFormat.qrCode]
  );

  @override
  void initState() {
    super.initState();
    _webSocketService.connect();
    _webSocketSubscription = _webSocketService.messages.listen((message) {
      if (message['event'] == 'CUSTOM_EVENT' && message['data'] == 'disconect') {
        if (mounted) { // Garante que o widget ainda está na árvore antes de navegar.
          Navigator.pop(context);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {

    const double verticalOffser = -120;
    final scanWindow = Rect.fromCenter(
      center: MediaQuery.of(context).size.center(Offset(0, verticalOffser)),
      width: 250,
      height: 250
    );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).primaryColor,
        elevation: 0,
        centerTitle: true,
        title: const Text('Scanner de QR Code', style: TextStyle(color: Colors.white),),
        actions: [
          Statusconectionwithwebsocket(webSocketService: _webSocketService, webSocketSubscription: _webSocketSubscription),
        ],
      ),
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          MobileScanner(
            controller: cameraController,
            scanWindow: scanWindow,
            onDetect: (barcode) {
              cameraController.stop();
              final List<Barcode> barcodes = barcode.barcodes;

              if (barcodes.isNotEmpty) {
                final String? code = barcodes.first.rawValue;
                if (code != null) {
                  sendData(code);
                  if (mounted) {
                    Future.delayed(const Duration(seconds: 1), () => {
                      Navigator.pop(context)
                    });
                  }
                }
              }
            }
          ),
          CustomPaint(
            painter: ScannerOverlay(scanWindow: scanWindow),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Aponte a câmera para o QR code',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      )
    );
  }

  void sendData(String data) {
    var message = MassegeModel(
        to: 'attendance_page',
        from: 'qr_scanner_screen',
        event: 'CUSTOM_EVENT',
        data: data,
    );
    _webSocketService.sendMessage(message);
  }

  @override
  void dispose() {
    _webSocketSubscription?.cancel();
    _webSocketService.dispose();
    cameraController.dispose();
    super.dispose();
  }
}

class ScannerOverlay extends CustomPainter {
  final Rect scanWindow;

  ScannerOverlay({required this.scanWindow});

  @override
  void paint(Canvas canvas, Size size) {
    final backgroundPath = Path()
      ..addRect(Rect.largest);
    final cutoutPath = Path()
      ..addRRect(RRect.fromRectAndCorners(scanWindow,
        topLeft: const Radius.circular(8),
        topRight: const Radius.circular(8),
        bottomLeft: const Radius.circular(8),
        bottomRight: const Radius.circular(8),
      ));

    final backgroundPaint = Paint()
      ..color = Colors.black.withOpacity(0.5)
      ..style = PaintingStyle.fill
      ..blendMode = BlendMode.dstOut;

    final backgroundWithCutout = Path.combine(
      PathOperation.difference,
      backgroundPath,
      cutoutPath,
    );
    canvas.drawPath(backgroundWithCutout, backgroundPaint);

    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;

    canvas.drawRRect(RRect.fromRectAndCorners(scanWindow,
      topLeft: const Radius.circular(8),
      topRight: const Radius.circular(8),
      bottomLeft: const Radius.circular(8),
      bottomRight: const Radius.circular(8),
    ), borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}