import 'package:get/get.dart';

import '../controllers/qr_scanner_controller.dart';

class QrCodeScannerBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(QrScannerController());
  }
}