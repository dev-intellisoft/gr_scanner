import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:webcam_doc/widgets/MyApp.dart';

import 'controllers/web_socket_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final String deviceName = await getDeviceName();

  Get.put(WebSocketController(deviceName), permanent: true);
  await dotenv.load(fileName: ".env");
  runApp(const MyApp());
}

Future<String> getDeviceName() async {
  DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
  String deviceName = "Nome Desconhecido";

  try {
    if (Platform.isAndroid) {
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
      deviceName = androidInfo.model;
    } else if (Platform.isIOS) {
      IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
      deviceName = iosInfo.name;
    }
  } catch (e) {
    debugPrint('Erro ao obter informações do dispositivo: $e');
  }

  // 1. Decodifica a string para reverter qualquer codificação de URL (como %20 para espaço)
  deviceName = Uri.decodeComponent(deviceName);

  // 2. Aplica a expressão regular para remover caracteres especiais
  final RegExp regex = RegExp(r'[^a-zA-Z0-9 ]');
  deviceName = deviceName.replaceAll(regex, '');
  deviceName = deviceName.replaceAll(' ', '_');

  return deviceName;
}