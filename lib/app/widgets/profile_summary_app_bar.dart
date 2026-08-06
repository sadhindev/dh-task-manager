import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:task_manager_with_complete/app/bindings/auth_controller.dart';
import 'package:task_manager_with_complete/config/app_routes.dart';

class ProfileSummaryAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ProfileSummaryAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.green,
      title: GestureDetector(
        onTap: () {
          Get.toNamed(AppRoutes.updateProfile);
        },
        child: GetX<AuthController>(
          builder: (authController) {
            final user = authController.user.value;
            
            Uint8List? imageBytes;
            if (user?.photo != null && user!.photo!.isNotEmpty) {
              try {
                // If it's a base64 string (check for header or just try decoding)
                String base64String = user.photo!;
                if (base64String.contains(',')) {
                  base64String = base64String.split(',').last;
                }
                imageBytes = base64Decode(base64String);
              } catch (e) {
                // Not a base64 string, maybe a URL
              }
            }

            return Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.white,
                  backgroundImage: imageBytes != null 
                      ? MemoryImage(imageBytes) 
                      : (user?.photo != null && user!.photo!.isNotEmpty && user.photo!.startsWith('http'))
                          ? NetworkImage(user.photo!) as ImageProvider
                          : null,
                  child: (imageBytes == null && (user?.photo == null || user!.photo!.isEmpty || !user.photo!.startsWith('http')))
                      ? const Icon(Icons.person, color: Colors.green)
                      : null,
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.fullName ?? 'User Name',
                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      user?.email ?? 'user@email.com',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ],
                )
              ],
            );
          }
        ),
      ),
      actions: [
        IconButton(
          onPressed: () {
            Get.find<AuthController>().logout();
          },
          icon: const Icon(Icons.logout, color: Colors.white),
        )
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
