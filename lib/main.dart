

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:task_manager_with_complete/app/bindings/global_binding.dart';
import 'package:task_manager_with_complete/config/app_routes.dart';

import 'package:task_manager_with_complete/app/bindings/theme_controller.dart';

void main() async {
  // Initialize GetStorage
  await GetStorage.init();
  Get.put(ThemeController());
  runApp(const TaskManagerApp());
}

class TaskManagerApp extends StatelessWidget {
  const TaskManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'DH Tasks',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: Get.find<ThemeController>().theme,
      initialRoute: AppRoutes.splash,
      getPages: AppRoutes.getPages,
      initialBinding: GlobalBinding(),
    );
  }
}







