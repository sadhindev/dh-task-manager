import 'package:get/get.dart';
import 'package:task_manager_with_complete/app/bindings/auth_controller.dart';
import 'package:task_manager_with_complete/app/bindings/task_controller.dart';

class GlobalBinding extends Bindings {
  @override
  void dependencies() {
    // Initialize controllers globally
    Get.put(AuthController(), permanent: true);
    Get.put(TaskController(), permanent: true);
  }
}