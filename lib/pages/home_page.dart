import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:webcam_doc/pages/documento_page.dart';
import 'package:webcam_doc/pages/qr_code_scanner.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final _channel = WebSocketChannel.connect(
        Uri.parse('${dotenv.env['WEBSOCKET_URL_TEST']}/home_page')
    );

    _channel.stream.listen((message) {
      var massege = jsonDecode(message);
      if (massege['event'] == 'QR-CODE-SCAN') {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const QrScannerScreen(),
            fullscreenDialog: true,
          ),
        );
      } else if (massege['event'] == 'SCANNER-DOCUMENTO') {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const DocumentoPage(),
            fullscreenDialog: true,
          ),
        );
      }
    });

    return Scaffold( // Adicionado Scaffold para uma estrutura de página adequada
      appBar: AppBar(
        title: const Text('Tela Principal', style: TextStyle(color: Colors.white),),
        backgroundColor: Theme.of(context).primaryColor,
        elevation: 0,
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center, // Centraliza os filhos verticalmente
          crossAxisAlignment: CrossAxisAlignment.center, // Centraliza os filhos horizontalmente
          children: [
            const Text(
              'Escanear Documento',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            CircleAvatar(
              radius: 40,
              backgroundColor: Colors.blue.shade700,
              child: IconButton(
                icon: const Icon(Icons.scanner, color: Colors.white, size: 40),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const DocumentoPage(),
                    fullscreenDialog: true,
                  ),
                ),
                tooltip: 'Abrir scanner de Documento',
              ),
            ),

            const SizedBox(height: 40),

            const Text(
              'Escanear QR Code',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            CircleAvatar(
              radius: 40,
              backgroundColor: Colors.blue.shade700,
              child: IconButton(
                icon: const Icon(Icons.qr_code_scanner, color: Colors.white, size: 40),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const QrScannerScreen(),
                    fullscreenDialog: true,
                  )
                ),
                tooltip: 'Abrir scanner de QR Code',
              ),
            ),
          ],
        ),
      ),
    );
  }
}