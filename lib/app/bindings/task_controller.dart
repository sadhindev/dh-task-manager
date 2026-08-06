import 'package:get/get.dart';
import 'package:task_manager_with_complete/data/models/task_model.dart';
import 'package:task_manager_with_complete/data/services/api_service.dart';
import 'package:task_manager_with_complete/utils/constants/app_constants.dart';
import 'package:task_manager_with_complete/app/bindings/auth_controller.dart';

class TaskController extends GetxController {
  final ApiService _apiService = ApiService();

  // Observable variables
  var isLoading = false.obs;
  var allTasks = <TaskModel>[].obs;
  var pendingTasks = <TaskModel>[].obs;
  var inProgressTasks = <TaskModel>[].obs;
  var completedTasks = <TaskModel>[].obs;
  var canceledTasks = <TaskModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    final authController = Get.find<AuthController>();
    if (authController.token.value.isNotEmpty) {
      getTasks(token: authController.token.value);
    }
  }

  // Get All Tasks (Loop through statuses)
  Future<bool> getTasks({required String token}) async {
    try {
      isLoading.value = true;
      allTasks.clear();
      
      final statuses = ['New', 'Completed', 'Cancelled', 'Progress'];
      bool anyError = false;

      for (var status in statuses) {
        final response = await _apiService.get(
          endpoint: '${AppConstants.listTaskByStatusEndpoint}/$status',
          token: token,
        );

        if (response.statusCode == 200 && response.data['status'] == 'success') {
          final data = response.data['data'] as List;
          final tasks = data.map((task) => TaskModel.fromJson(task)).toList();
          allTasks.addAll(tasks);
        } else {
          anyError = true;
        }
      }

      _filterTasks();
      return !anyError;
    } catch (e) {
      Get.snackbar('Error', 'Failed to load tasks: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Create Task
  Future<bool> createTask({
    required String token,
    required String title,
    required String description,
    required String status,
  }) async {
    try {
      isLoading.value = true;
      final response = await _apiService.post(
        endpoint: AppConstants.createTaskEndpoint,
        token: token,
        data: {
          'title': title,
          'description': description,
          'status': status,
        },
      );

      if (response.statusCode == 200 && response.data['status'] == 'success') {
        getTasks(token: token); // Refresh all
        Get.snackbar('Success', 'Task created successfully');
        return true;
      }
      return false;
    } catch (e) {
      Get.snackbar('Error', 'Failed to create task: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Update Task Status (Using GET as per API docs)
  Future<bool> updateTaskStatus({
    required String token,
    required String taskId,
    required String status,
  }) async {
    try {
      isLoading.value = true;
      final response = await _apiService.get(
        endpoint: '${AppConstants.updateTaskStatusEndpoint}/$taskId/$status',
        token: token,
      );

      if (response.statusCode == 200 && response.data['status'] == 'success') {
        getTasks(token: token); // Refresh all
        return true;
      }
      return false;
    } catch (e) {
      Get.snackbar('Error', 'Failed to update task: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Delete Task (Using GET as per API docs)
  Future<bool> deleteTask({
    required String token,
    required String taskId,
  }) async {
    try {
      isLoading.value = true;
      final response = await _apiService.get(
        endpoint: '${AppConstants.deleteTaskEndpoint}/$taskId',
        token: token,
      );

      if (response.statusCode == 200 && response.data['status'] == 'success') {
        getTasks(token: token); // Refresh all
        Get.snackbar('Success', 'Task deleted successfully');
        return true;
      }
      return false;
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete task: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Filter Tasks by Status
  void _filterTasks() {
    pendingTasks.value = allTasks
        .where((task) => task.status == 'New')
        .toList();
    inProgressTasks.value = allTasks
        .where((task) => task.status == 'Progress')
        .toList();
    completedTasks.value = allTasks
        .where((task) => task.status == 'Completed')
        .toList();
    canceledTasks.value = allTasks
        .where((task) => task.status == 'Cancelled')
        .toList();
  }

  // Get task count by status
  int get totalTasks => allTasks.length;
  int get pendingCount => pendingTasks.length;
  int get inProgressCount => inProgressTasks.length;
  int get completedCount => completedTasks.length;
  int get canceledCount => canceledTasks.length;
}
