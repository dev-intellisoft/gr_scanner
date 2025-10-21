import 'package:get/get.dart';

import '../controllers/documento_controller.dart';

class DocumentoBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DocumentoController>(() => DocumentoController());
  }
}