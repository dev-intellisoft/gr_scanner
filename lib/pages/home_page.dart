
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:webcam_doc/controllers/home_page_controller.dart';
import 'package:webcam_doc/controllers/web_socket_controller.dart';
import 'package:webcam_doc/widgets/status_conection_with_websocket.dart';

class HomePage extends GetView<HomePageController> {
  HomePage({super.key});

  final wsController = Get.find<WebSocketController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold( // Adicionado Scaffold para uma estrutura de página adequada
      appBar: AppBar(
        title: const Text('Tela Principal', style: TextStyle(color: Colors.white),),
        backgroundColor: Theme.of(context).primaryColor,
        elevation: 0,
        centerTitle: true,
        actions: [
          StatusConnectionWithWebSocket(),
        ]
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
                onPressed: (){},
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
                onPressed: (){},
                tooltip: 'Abrir scanner de QR Code',
              ),
            ),
          ],
        ),
      ),
    );
  }
}