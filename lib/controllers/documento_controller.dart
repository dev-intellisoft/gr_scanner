import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:webcam_doc/controllers/web_socket_controller.dart';

import '../models/massege_model.dart';
import '../utils/extrair_dados_de_patient.dart';

class DocumentoController extends GetxController {
  RxList<CameraDescription> cameras = <CameraDescription>[].obs;
  Rx<CameraController?> controller = Rx<CameraController?>(null);
  Rx<XFile?> imagem = Rx<XFile?>(null);
  RxBool isScanning = false.obs;
  RxBool isCameraInitialized = false.obs;

  late final WebSocketController ws;
  StreamSubscription? sub;

  @override
  void onInit() {
    super.onInit();
    ws = Get.find<WebSocketController>();
    _listenWebSocket();   // <-- Agora ouvimos o WebSocket
    _loadCameras();
  }

  @override
  void onClose() {
    sub?.cancel();               // OK
    controller.value?.dispose(); // OK
    super.onClose();
  }

  void _listenWebSocket() {
    debugPrint("=== LISTEN WEBSOCKET ===");
    sub = ws.messages.listen((raw) {
      if (raw is List) {
        for (var item in raw) {
          if (item is Map<String, dynamic>){
            _process(item);
          }
        }
        return;
      }

      if (raw is Map<String, dynamic>) {
        _process(raw as Map<String, dynamic>);
      }
    });
  }

  void _process(Map<String, dynamic> event) {
    if (event['to'] != null && event['to'] != ws.deviceName) return;
    // tirarFoto().timeout(const Duration(seconds: 5));
    // switch (event['event']) {
    //   case 'SCANNER-DOCUMENTO':
    //     tirarFoto();   // backend pediu foto
    //     break;
    //
    //   case 'CUSTOM_EVENT':
    //     if (event['data'] == 'disconect') Get.back();
    //     break;
    // }
  }

  Future<void> _loadCameras() async {
    try {
      final availableCam = await availableCameras();
      if (availableCam.isNotEmpty) {
        cameras.assignAll(availableCam);
        _startCamera();
      }
    } catch (e) {
      debugPrint("Erro ao carregar cam: $e");
    }
  }

  void _startCamera() {
    if (cameras.isNotEmpty) {
      _previewCamera(cameras.first);
    }
  }

  Future<void> _previewCamera(CameraDescription cam) async {
    if (controller.value != null) {
      await controller.value?.dispose();
    }

    final camController = CameraController(
      cam,
      ResolutionPreset.ultraHigh,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    controller.value = camController;

    try {
      await camController.initialize();
      isCameraInitialized.value = true;
    } catch (_) {
      isCameraInitialized.value = false;
    }
  }

  Future<void> tirarFoto() async {
    if (isScanning.value) return;
    if (controller.value == null) return;
    if (!controller.value!.value.isInitialized) return;
    if (controller.value!.value.isTakingPicture) return;

    isScanning.value = true;

    try {
      final file = await controller.value!.takePicture();
      imagem.value = file;
      await processarImagem(file);
    } catch (e) {
      isScanning.value = false;
      imagem.value = null;
    }
  }

  Future<void> processarImagem(XFile file) async {
    final input = InputImage.fromFile(File(file.path));
    final recognizer = TextRecognizer();

    try {
      final recognizedText = await recognizer.processImage(input);
      final dados = ExtrairDadosDePatient.analisarTextoParaPaciente(
        recognizedText,
      );

      final message = MassegeModel(
        from: ws.deviceName,
        to: ws.toSend ?? 'GR_PAGE_ATTENDANCE',
        event: 'SCANNER-DOCUMENTO',
        data: dados.toJson(),   // <-- NÃO JSON STRING! Envie direto
      );
      ws.sendMessage(message);
      debugPrint('Dados do paciente: ${dados.toJson()}');
      Future.delayed(const Duration(seconds: 1), () => Get.back());
    } finally {
      await recognizer.close();
      isScanning.value = false;
    }
  }
}
