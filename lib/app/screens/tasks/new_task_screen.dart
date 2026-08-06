import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:task_manager_with_complete/app/bindings/task_controller.dart';
import 'package:task_manager_with_complete/app/bindings/auth_controller.dart';
import 'package:task_manager_with_complete/app/widgets/profile_summary_app_bar.dart';
import 'package:task_manager_with_complete/app/widgets/summary_card.dart';
import 'package:task_manager_with_complete/app/widgets/task_card.dart';
import 'package:task_manager_with_complete/app/widgets/screen_background.dart';
import 'package:task_manager_with_complete/config/app_routes.dart';
import 'package:task_manager_with_complete/data/models/task_model.dart';

class NewTaskScreen extends StatefulWidget {
  const NewTaskScreen({super.key});

  @override
  State<NewTaskScreen> createState() => _NewTaskScreenState();
}

class _NewTaskScreenState extends State<NewTaskScreen> {
  final TaskController _taskController = Get.find<TaskController>();
  final AuthController _authController = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const ProfileSummaryAppBar(),
      body: ScreenBackground(
        child: Column(
          children: [
            _buildSummarySection(),
            Expanded(
              child: Obx(() {
                if (_taskController.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }
                return ListView.builder(
                  itemCount: _taskController.pendingTasks.length,
                  itemBuilder: (context, index) {
                    final task = _taskController.pendingTasks[index];
                    return TaskCard(
                      title: task.title,
                      description: task.description,
                      date: task.createdAt ?? '',
                      status: task.status,
                      onEdit: () {
                        _showUpdateStatusDialog(task);
                      },
                      onDelete: () {
                        _taskController.deleteTask(
                          token: _authController.token.value,
                          taskId: task.id ?? '',
                        );
                      },
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Get.toNamed(AppRoutes.addNewTask);
        },
        backgroundColor: Colors.green,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _showUpdateStatusDialog(TaskModel task) {
    String selectedStatus = task.status;
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Update Status'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: ['New', 'Progress', 'Completed', 'Cancelled'].map((status) {
                  return RadioListTile<String>(
                    title: Text(status),
                    value: status,
                    groupValue: selectedStatus,
                    onChanged: (value) {
                      setDialogState(() {
                        selectedStatus = value!;
                      });
                    },
                  );
                }).toList(),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    _taskController.updateTaskStatus(
                      token: _authController.token.value,
                      taskId: task.id ?? '',
                      status: selectedStatus,
                    );
                    Navigator.pop(context);
                  },
                  child: const Text('Update'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildSummarySection() {
    return Obx(() {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              SummaryCard(count: _taskController.pendingCount.toString(), title: 'New'),
              SummaryCard(count: _taskController.inProgressCount.toString(), title: 'Progress'),
              SummaryCard(count: _taskController.completedCount.toString(), title: 'Completed'),
              SummaryCard(count: _taskController.canceledCount.toString(), title: 'Canceled'),
            ],
          ),
        ),
      );
    });
  }
}
