import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:webcam_doc/models/massege_model.dart';
import 'package:webcam_doc/models/patient_model.dart';
import 'package:webcam_doc/utils/convert_date.dart';

class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  final WebSocketChannel channel = WebSocketChannel.connect(
      Uri.parse('${dotenv.env['WEBSOCKET_URL_TEST']}/qr_scanner_screen')
  );
  final MobileScannerController cameraController = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    formats: [BarcodeFormat.qrCode]
  );
  @override
  Widget build(BuildContext context) {
    channel.stream.listen((message) {
      var messageRead = jsonDecode(message);
      if (messageRead['event'] == 'CUSTOM_EVENT' && messageRead['data'] == 'disconect') {
        Navigator.pop(context);
      }
    });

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
      ),
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          MobileScanner(
            controller: cameraController,
            scanWindow: scanWindow,
            onDetect: (barcode) {
              final List<Barcode> barcodes = barcode.barcodes;

              if (barcodes.isNotEmpty) {
                final String? code = barcodes.first.rawValue;
                if (code != null) {
                  sendData(code);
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

  @override
  void dispose() {
    cameraController.dispose();
    super.dispose();
  }

  void sendData(String data) {
    final Map<String, dynamic> patient = json.decode(data);
    var message = MassegeModel(
        to: 'attendance_page',
        from: 'qr_scanner_screen',
        event: 'CUSTOM_EVENT',
        data: 'informações para o atendimento',
        patient: PatientModel(
            name: patient['nome'],
            cpf: patient['cpf'],
            birthDate: patient['data_nasc'] != null ? ConvertDate.convertDateToDateTime(patient['data_nasc']) : DateTime.now(),
            posibilities: patient['posibilities'] ?? []
        )
    ).toJson();

    channel.sink.add(
      json.encode(message),
    );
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