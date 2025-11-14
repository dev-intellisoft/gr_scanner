import 'package:get/get.dart';
import 'package:webcam_doc/controllers/web_socket_controller.dart';

import '../controllers/home_page_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomePageController>(() => HomePageController());
  }
}