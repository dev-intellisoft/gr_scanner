import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:webcam_doc/controllers/web_socket_controller.dart';


class StatusConnectionWithWebSocket extends StatelessWidget {
  const StatusConnectionWithWebSocket({super.key});

  @override
  Widget build(BuildContext context) {
    final ws = Get.find<WebSocketController>();

    return Obx(() {
      final bool isConnected = ws.isConnected.value;
      return Padding(
        padding: const EdgeInsets.only(right: 16.0),
        child: Tooltip(
          message: isConnected ? 'Connected' : 'Disconnected',
          child: Icon(
            Icons.circle,
            color: isConnected ? Colors.green : Colors.red,
            size: 16,
          ),
        ),
      );
    });
  }
}
