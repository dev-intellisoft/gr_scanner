import 'package:get/get.dart';
import 'package:webcam_doc/controllers/home_page_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(HomePageController());
  }
}
