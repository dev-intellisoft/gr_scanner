import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:webcam_doc/services/web_socket_service.dart';
import 'package:webcam_doc/widgets/MyApp.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Get.put(() => WebSocketService('iPhone13'));
  await dotenv.load(fileName: ".env");
  runApp(const MyApp());
}
