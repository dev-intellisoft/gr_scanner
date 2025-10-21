import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../models/massege_model.dart';
import '../services/web_socket_service.dart';
import '../utils/extrair_dados_de_patient.dart';

class DocumentoController extends GetxController {
  final WebSocketService webSocketService = WebSocketService('app_scanner');
  StreamSubscription? webSocketSubscription;

  RxList<CameraDescription> cameras = <CameraDescription>[].obs;
  Rx<CameraController?> controller = Rx<CameraController?>(null);
  Rx<XFile?> imagem = Rx<XFile?>(null);
  Rx<String?> textoExtraido = Rx<String?>(null);
  RxBool isScanning = false.obs;
  RxBool isCameraInitialized = false.obs;

  String? to;
  String? from;

  @override
  void onInit() {
    super.onInit();
    _init();
  }

  @override
  void onClose() {
    webSocketSubscription?.cancel();
    webSocketService.dispose();
    controller.value?.dispose();
    super.onClose();
  }

  Future<void> _init() async {
    await _loadCameras();
    webSocketService.connect();
    Future.delayed(const Duration(seconds: 3), () {
      if (!isScanning.value) {
        tirarFoto();
      }
    });
  }

  Future<void> _loadCameras() async {
    try {
      final availableCam = await availableCameras();
      if (availableCam.isNotEmpty) {
        cameras.assignAll(availableCam);
        _startCamera();
      } else {
        debugPrint('Nenhuma câmera disponível.');
        // isCameraAvailable.value = false;
      }
    } on CameraException catch (error) {
      debugPrint('Erro ao carregar câmeras: ${error.description}');
    }
  }

  void _startCamera() {
    if (cameras.isNotEmpty) {
      _previewCamera(cameras.first);
    }
  }

  Future<void> _previewCamera(CameraDescription camera) async {
    if (controller.value != null) {
      await controller.value!.dispose();
    }

    final CameraController cameraController = CameraController(
      camera,
      ResolutionPreset.ultraHigh,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    controller.value = cameraController;

    try {
      await cameraController.initialize();
      isCameraInitialized.value = true;
    } on CameraException catch (error) {
      debugPrint('Erro ao inicializar câmera: ${error.description}');
      isCameraInitialized.value = false;
    }
  }

  Future<void> tirarFoto() async {
    if (isScanning.value || controller.value == null || !controller.value!.value.isInitialized) return;

    if (controller.value!.value.isTakingPicture) {
      return;
    }

    isScanning.value = true;
    imagem.value = null;
    textoExtraido.value = null;

    try {
      final file = await controller.value!.takePicture();
      imagem.value = file;
      await processarImagem(file);
    } on CameraException catch (e) {
      debugPrint('Erro ao tirar foto: ${e.description}');
      isScanning.value = false;
      imagem.value = null;
    }
  }

  Future<void> processarImagem(XFile file) async {
    final inputImage = InputImage.fromFile(File(file.path));
    final textRecognizer = TextRecognizer();

    try {
      final recognizedText = await textRecognizer.processImage(inputImage);
      final dadosPaciente = ExtrairDadosDePatient.analisarTextoParaPaciente(
        recognizedText,
      );

      textoExtraido.value = recognizedText.text;

      final message = MassegeModel(
        from: 'app_scanner',
        to: 'patient_add_page', // to ?? 'patient_add_page',
        event: 'CUSTOM_EVENT',
        data: jsonEncode(dadosPaciente),
      );

      webSocketService.sendMessage(message);
      debugPrint(
        'Dados enviados via WebSocket: ${jsonEncode(message.toJson())}',
      );

      // Fecha a página após um breve atraso
      Future.delayed(const Duration(seconds: 1), () => Get.back());
    } catch (e) {
      debugPrint('Erro ao processar a imagem: $e');
    } finally {
      await textRecognizer.close();
      isScanning.value = false;
    }
  }
}
