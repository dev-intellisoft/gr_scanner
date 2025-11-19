import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:webcam_doc/models/massege_model.dart';
import '../services/web_socket_service.dart';

class WebSocketController extends GetxController {
  final String deviceName;
  late String toSend;
  late final WebSocketService _webSocketService;

  final isConnected = false.obs;
  final messages = <Map<String, dynamic>>[].obs;

  StreamSubscription? _statusSub;
  StreamSubscription? _messageSub;

  WebSocketController(this.deviceName);

  @override
  void onInit() {
    super.onInit();

    // Service global da conexão WebSocket do app
    _webSocketService = WebSocketService(deviceName);

    // Escuta status
    _statusSub = _webSocketService.connectionStatus.listen((status) {
      debugPrint("WebSocketController recebeu status: $status");
      isConnected.value = status;
    });

    // Escuta mensagens
    _messageSub = _webSocketService.messages.listen((data) {
      messages.add(data);
    });

    // Conectar uma única vez
    _webSocketService.connect();
  }

  void sendMessage(MassegeModel message) {
    _webSocketService.sendMessage(message);
  }

  void forceReconnect() {
    // reconexão segura
    _webSocketService.disconnect();
    Future.delayed(const Duration(milliseconds: 200), () {
      _webSocketService.connect();
    });
  }

  @override
  void onClose() {
    // ❗ NÃO FECHAR STREAMS DO SERVIÇO
    // Apenas cancelar a escuta
    _statusSub?.cancel();
    _messageSub?.cancel();
    super.onClose();
  }
}
