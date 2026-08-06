import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:task_manager_with_complete/app/bindings/task_controller.dart';
import 'package:task_manager_with_complete/app/bindings/auth_controller.dart';
import 'package:task_manager_with_complete/app/widgets/profile_summary_app_bar.dart';
import 'package:task_manager_with_complete/app/widgets/task_card.dart';
import 'package:task_manager_with_complete/app/widgets/screen_background.dart';
import 'package:task_manager_with_complete/data/models/task_model.dart';
import 'package:intl/intl.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final TaskController _taskController = Get.find<TaskController>();
  final AuthController _authController = Get.find<AuthController>();
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const ProfileSummaryAppBar(),
      body: ScreenBackground(
        child: Column(
          children: [
            _buildCalendar(),
            const Divider(),
            Expanded(
              child: Obx(() {
                if (_taskController.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                final tasksForSelectedDay = _taskController.allTasks.where((task) {
                  if (task.createdAt == null) return false;
                  try {
                    DateTime taskDate = DateFormat("dd-MM-yyyy").parse(task.createdAt!);
                    return isSameDay(taskDate, _selectedDay);
                  } catch (e) {
                    return false;
                  }
                }).toList();

                if (tasksForSelectedDay.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.event_busy, size: 60, color: Colors.grey.withOpacity(0.5)),
                        const SizedBox(height: 8),
                        const Text(
                          'No tasks for this day',
                          style: TextStyle(color: Colors.grey, fontSize: 16),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: tasksForSelectedDay.length,
                  itemBuilder: (context, index) {
                    final task = tasksForSelectedDay[index];
                    return TaskCard(
                      title: task.title,
                      description: task.description,
                      date: task.createdAt ?? '',
                      status: task.status,
                      onEdit: () => _showUpdateStatusDialog(task),
                      onDelete: () => _taskController.deleteTask(
                        token: _authController.token.value,
                        taskId: task.id ?? '',
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCalendar() {
    return Card(
      margin: const EdgeInsets.all(12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: TableCalendar(
        firstDay: DateTime.utc(2020, 1, 1),
        lastDay: DateTime.utc(2030, 12, 31),
        focusedDay: _focusedDay,
        selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
        onDaySelected: (selectedDay, focusedDay) {
          setState(() {
            _selectedDay = selectedDay;
            _focusedDay = focusedDay;
          });
        },
        calendarStyle: CalendarStyle(
          selectedDecoration: const BoxDecoration(
            color: Colors.green,
            shape: BoxShape.circle,
          ),
          todayDecoration: BoxDecoration(
            color: Colors.green.withOpacity(0.3),
            shape: BoxShape.circle,
          ),
          markerDecoration: const BoxDecoration(
            color: Colors.orange,
            shape: BoxShape.circle,
          ),
        ),
        headerStyle: const HeaderStyle(
          formatButtonVisible: false,
          titleCentered: true,
        ),
        eventLoader: (day) {
          return _taskController.allTasks.where((task) {
            if (task.createdAt == null) return false;
            try {
              DateTime taskDate = DateFormat("dd-MM-yyyy").parse(task.createdAt!);
              return isSameDay(taskDate, day);
            } catch (e) {
              return false;
            }
          }).toList();
        },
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
