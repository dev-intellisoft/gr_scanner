import 'package:get/get.dart';
import 'package:webcam_doc/models/massege_model.dart';
import '../services/web_socket_service.dart';

class WebSocketController extends GetxController {
  final String deviceName;
  late final WebSocketService _webSocketService;

  // Estados reativos
  final isConnected = false.obs;
  final messages = <Map<String, dynamic>>[].obs;

  WebSocketController(this.deviceName);

  @override
  void onInit() {
    super.onInit();

    _webSocketService = WebSocketService(deviceName);

    // Ouvir o status de conexão
    _webSocketService.connectionStatus.listen((status) {
      isConnected.value = status;
    });

    // Ouvir as mensagens
    _webSocketService.messages.listen((data) {
      messages.add(data);
    });

    // Conectar automaticamente
    _webSocketService.connect();
  }

  void sendMessage(MassegeModel message) {
    _webSocketService.sendMessage(message);
  }

  void reconnect() {
    _webSocketService.connect();
  }

  void disconnect() {
    _webSocketService.disconnect();
  }

  @override
  void onClose() {
    _webSocketService.dispose();
    super.onClose();
  }
}
