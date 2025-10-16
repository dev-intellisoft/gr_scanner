import 'dart:async';

import 'package:flutter/material.dart';

import '../services/web_socket_service.dart';

class Statusconectionwithwebsocket extends StatefulWidget {
  final WebSocketService webSocketService;
  final StreamSubscription? webSocketSubscription;
  const Statusconectionwithwebsocket({super.key, required this.webSocketService, required this.webSocketSubscription});

  @override
  State<Statusconectionwithwebsocket> createState() => _StatusconectionwithwebsocketState();
}

class _StatusconectionwithwebsocketState extends State<Statusconectionwithwebsocket> {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: widget.webSocketService.connectionStatus, // Ouvindo o novo stream
      initialData: widget.webSocketService.isConnected, // Estado inicial
      builder: (context, snapshot) {
        final isConnected = snapshot.data ?? false;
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
      },
    );
  }
}
