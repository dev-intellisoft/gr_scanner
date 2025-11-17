import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:webcam_doc/models/massege_model.dart';

class WebSocketService {
  final String _from;

  WebSocketChannel? _channel;
  StreamSubscription? _channelSubscription;

  bool _disposed = false;
  bool _isConnected = false;
  bool get isConnected => _isConnected;

  /// evita múltiplas reconexões paralelas
  bool _reconnecting = false;

  /// STREAMS
  final StreamController<dynamic> _messageController =
  StreamController<dynamic>.broadcast();

  final StreamController<bool> _connectionStatusController =
  StreamController<bool>.broadcast();

  Stream<dynamic> get messages => _messageController.stream;
  Stream<bool> get connectionStatus => _connectionStatusController.stream;

  WebSocketService(this._from);

  void connect() {
    if (_disposed) {
      debugPrint("Tentativa de conectar após dispose — bloqueado.");
      return;
    }

    if (_isConnected) {
      debugPrint("WS já está conectado. Ignorando.");
      return;
    }

    final url = "${dotenv.env['WEBSOCKET_URL_TEST']}/ws/$_from";
    debugPrint("Conectando ao WebSocket: $url");

    try {
      _channelSubscription?.cancel();
      _channel = WebSocketChannel.connect(Uri.parse(url));

      _channelSubscription = _channel!.stream.listen(
        _onMessage,
        onError: _onError,
        onDone: _onDone,
        cancelOnError: true,
      );
      _updateConnectionStatus(true);
    } catch (e) {
      debugPrint("Falha ao conectar WebSocket: $e");
      _updateConnectionStatus(false);
      _scheduleReconnect();
    }
  }

  void _onMessage(dynamic rawMessage) {
    try {
      if (!_isConnected) {
        _updateConnectionStatus(true);
      }

      debugPrint("WS Recebido: $rawMessage");

      final decoded = jsonDecode(rawMessage);

      if (decoded is List) {
        for (var event in decoded) {
          if (event is Map<String, dynamic>) {
            _messageController.add(event);
          }
        }
        return;
      }

      if (decoded is Map<String, dynamic>) {
        _messageController.add(decoded);
        return;
      }

      debugPrint("Mensagem ignorada (formato inesperado).");

    } catch (e) {
      debugPrint("Erro ao decodificar mensagem WS: $e");
    }
  }

  void _updateConnectionStatus(bool newStatus) {
    if (_isConnected == newStatus) return;

    _isConnected = newStatus;
    _connectionStatusController.add(newStatus);

    debugPrint("🔄 WS Status -> $newStatus");
  }

  void _onError(error) {
    debugPrint("Erro no WebSocket: $error");

    _updateConnectionStatus(false);
    _scheduleReconnect();
  }

  void _onDone() {
    debugPrint("WebSocket encerrado");

    _updateConnectionStatus(false);
    _scheduleReconnect();
  }

 void _scheduleReconnect() {
    if (_disposed || _reconnecting) return;

    _reconnecting = true;

    debugPrint("Tentando reconectar em 5s...");
    Future.delayed(const Duration(seconds: 5), () {
      _reconnecting = false;

      if (!_disposed && !_isConnected) {
        debugPrint("Reconectando...");
        connect();
      }
    });
  }

  void sendMessage(MassegeModel message) {
    if (!_isConnected || _channel == null) {
      debugPrint("WS desconectado — não é possível enviar a mensagem");
      return;
    }

    try {
      final jsonMsg = jsonEncode(message.toJson());
      _channel!.sink.add(jsonMsg);

      debugPrint("WS Enviado: $jsonMsg");

    } catch (e) {
      debugPrint("Falha ao enviar mensagem WS: $e");
    }
  }

  void disconnect() {
    _channelSubscription?.cancel();
    _channel?.sink.close();
    _updateConnectionStatus(false);
    debugPrint("WS desconectado manualmente");
  }

  void dispose() {
    _disposed = true;
    _channelSubscription?.cancel();
    _channel?.sink.close();
    try {
      _messageController.close();
      _connectionStatusController.close();
    } catch (_) {}
    _updateConnectionStatus(false);
    debugPrint("WebSocketService totalmente descartado");
  }
}