import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:task_manager_with_complete/app/bindings/task_controller.dart';
import 'package:task_manager_with_complete/app/widgets/profile_summary_app_bar.dart';
import 'package:task_manager_with_complete/app/widgets/task_card.dart';
import 'package:task_manager_with_complete/app/widgets/screen_background.dart';
import 'package:task_manager_with_complete/data/models/task_model.dart';
import 'package:task_manager_with_complete/app/bindings/auth_controller.dart';

class TaskStatusScreen extends StatefulWidget {
  final String status;

  const TaskStatusScreen({super.key, required this.status});

  @override
  State<TaskStatusScreen> createState() => _TaskStatusScreenState();
}

class _TaskStatusScreenState extends State<TaskStatusScreen> {
  final TaskController _taskController = Get.find<TaskController>();
  final AuthController _authController = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const ProfileSummaryAppBar(),
      body: ScreenBackground(
        child: Obx(() {
          if (_taskController.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }
          
          List<TaskModel> tasks;
          if (widget.status == 'Completed') {
            tasks = _taskController.completedTasks;
          } else if (widget.status == 'Progress') {
            tasks = _taskController.inProgressTasks;
          } else if (widget.status == 'Cancelled') {
            tasks = _taskController.canceledTasks;
          } else {
            tasks = _taskController.pendingTasks;
          }

          return ListView.builder(
            itemCount: tasks.length,
            itemBuilder: (context, index) {
              final task = tasks[index];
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
}
