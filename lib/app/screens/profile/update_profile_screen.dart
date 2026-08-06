import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:task_manager_with_complete/app/bindings/auth_controller.dart';
import 'package:task_manager_with_complete/app/bindings/theme_controller.dart';
import 'package:task_manager_with_complete/app/widgets/profile_summary_app_bar.dart';
import 'package:task_manager_with_complete/app/widgets/screen_background.dart';

class UpdateProfileScreen extends StatefulWidget {
  const UpdateProfileScreen({super.key});

  @override
  State<UpdateProfileScreen> createState() => _UpdateProfileScreenState();
}

class _UpdateProfileScreenState extends State<UpdateProfileScreen> {
  final TextEditingController _emailTEController = TextEditingController();
  final TextEditingController _firstNameTEController = TextEditingController();
  final TextEditingController _lastNameTEController = TextEditingController();
  final TextEditingController _mobileTEController = TextEditingController();
  final TextEditingController _passwordTEController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final AuthController _authController = Get.find<AuthController>();
  XFile? _pickedImage;

  @override
  void initState() {
    super.initState();
    final user = _authController.user.value;
    if (user != null) {
      _emailTEController.text = user.email;
      _firstNameTEController.text = user.firstName;
      _lastNameTEController.text = user.lastName;
      _mobileTEController.text = user.mobile ?? '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const ProfileSummaryAppBar(),
      body: ScreenBackground(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 24),
                  Text(
                    'Update Profile',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 24),
                  _buildPhotoPreview(),
                  const SizedBox(height: 32),
                  _buildSectionTitle('Personal Information'),
                  const SizedBox(height: 12),
                  _buildTextField(_emailTEController, 'Email', readOnly: true),
                  const SizedBox(height: 12),
                  _buildTextField(_firstNameTEController, 'First Name'),
                  const SizedBox(height: 12),
                  _buildTextField(_lastNameTEController, 'Last Name'),
                  const SizedBox(height: 12),
                  _buildTextField(_mobileTEController, 'Mobile'),
                  const SizedBox(height: 12),
                  _buildTextField(_passwordTEController, 'Password (Optional)',
                      obscureText: true),
                  const SizedBox(height: 32),
                  _buildSectionTitle('App Settings'),
                  const SizedBox(height: 12),
                  _buildThemeToggle(),
                  const SizedBox(height: 40),
                  Obx(() => SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _authController.isLoading.value
                              ? null
                              : _updateProfile,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: _authController.isLoading.value
                              ? const CircularProgressIndicator(color: Colors.white)
                              : const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text('Update Profile',
                                        style: TextStyle(
                                            color: Colors.white, fontSize: 16)),
                                    SizedBox(width: 8),
                                    Icon(Icons.arrow_forward_ios,
                                        size: 16, color: Colors.white),
                                  ],
                                ),
                        ),
                      )),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Colors.green,
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint,
      {bool readOnly = false, bool obscureText = false}) {
    return TextFormField(
      controller: controller,
      readOnly: readOnly,
      obscureText: obscureText,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Theme.of(context).cardColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      validator: (value) {
        if (!readOnly && !hint.contains('Optional')) {
          if (value?.trim().isEmpty ?? true) {
            return 'Enter $hint';
          }
        }
        return null;
      },
    );
  }

  Widget _buildPhotoPreview() {
    return Center(
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.green, width: 2),
            ),
            child: CircleAvatar(
              radius: 60,
              backgroundColor: Theme.of(context).cardColor,
              backgroundImage: _pickedImage != null
                  ? FileImage(File(_pickedImage!.path))
                  : (_authController.user.value?.photo != null &&
                          _authController.user.value!.photo!.isNotEmpty)
                      ? _getProfileImageProvider(
                          _authController.user.value!.photo!)
                      : null,
              child: (_pickedImage == null &&
                      (_authController.user.value?.photo == null ||
                          _authController.user.value!.photo!.isEmpty))
                  ? const Icon(Icons.person, size: 60, color: Colors.green)
                  : null,
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: GestureDetector(
              onTap: _pickImage,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
              ),
            ),
          ),
        ],
      ),
    );
  }

  ImageProvider? _getProfileImageProvider(String photo) {
    try {
      if (photo.startsWith('http')) {
        return NetworkImage(photo);
      }
      String base64String = photo;
      if (base64String.contains(',')) {
        base64String = base64String.split(',').last;
      }
      return MemoryImage(base64Decode(base64String));
    } catch (e) {
      return null;
    }
  }

  Widget _buildThemeToggle() {
    final themeController = Get.find<ThemeController>();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(
                themeController.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                color: Colors.green,
              ),
              const SizedBox(width: 12),
              const Text('Dark Mode',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
            ],
          ),
          Switch(
            value: themeController.isDarkMode,
            activeColor: Colors.green,
            onChanged: (value) {
              themeController.toggleTheme();
              setState(() {});
            },
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _pickedImage = image;
      });
    }
  }

  Future<void> _updateProfile() async {
    if (_formKey.currentState!.validate()) {
      String? base64Image;
      if (_pickedImage != null) {
        List<int> imageBytes = await _pickedImage!.readAsBytes();
        base64Image = base64Encode(imageBytes);
      }

      final success = await _authController.updateProfile(
        firstName: _firstNameTEController.text.trim(),
        lastName: _lastNameTEController.text.trim(),
        mobile: _mobileTEController.text.trim(),
        password:
            _passwordTEController.text.isNotEmpty ? _passwordTEController.text : null,
        photo: base64Image,
      );

      if (success) {
        Get.snackbar('Success', 'Profile updated successfully');
      }
    }
  }

  @override
  void dispose() {
    _emailTEController.dispose();
    _firstNameTEController.dispose();
    _lastNameTEController.dispose();
    _mobileTEController.dispose();
    _passwordTEController.dispose();
    super.dispose();
  }
}
