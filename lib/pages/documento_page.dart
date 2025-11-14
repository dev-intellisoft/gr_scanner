import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:webcam_doc/controllers/documento_controller.dart';
import 'package:webcam_doc/widgets/StatusConectionWithWebSocket.dart';

class DocumentoPage extends GetView<DocumentoController> {
  const DocumentoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
        ),
        backgroundColor: Theme.of(context).primaryColor,
        centerTitle: true,
        title: const Text('Scanner de Documentos', style: TextStyle(color: Colors.white),),
        actions: [
          // Statusconectionwithwebsocket(
          //   webSocketService: controller.webSocketService,
          //   webSocketSubscription: controller.webSocketSubscription
          // ),
        ],
      ),
      body: Center(
        child: Obx(() {
          return Stack(
            alignment: Alignment.center,
            children: [
              _cameraPreviewWidget(controller),
              if (controller.isScanning.value) _buildScanningOverlay(controller),
            ],
          );
        })
      ),
      floatingActionButton: Obx(() => FloatingActionButton(
        onPressed: null,
        // onPressed: controller.isScanning.value ? null : tirarFoto,
        backgroundColor: controller.isScanning.value ? Colors.grey : Theme.of(context).primaryColor,
        child: controller.isScanning.value
            ? const CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
        )
            : const Icon(Icons.camera_alt, color: Colors.white),
      )),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildScanningOverlay(DocumentoController controller) {
    return Container(
      color: Colors.black.withOpacity(0.5),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
            const SizedBox(height: 20),
            Text(
              controller.imagem.value == null
                  ? 'Capturando imagem...'
                  : 'Processando e extraindo dados...',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cameraPreviewWidget(DocumentoController controller) {
    if (!controller.isCameraInitialized.value || controller.controller.value == null) {
      return const Center(child: CircularProgressIndicator());
    } else {
      return CameraPreview(controller.controller.value!);
    }
  }
}
