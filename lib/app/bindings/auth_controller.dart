import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:task_manager_with_complete/data/models/user_model.dart';
import 'package:task_manager_with_complete/data/services/api_service.dart';
import 'package:task_manager_with_complete/utils/constants/app_constants.dart';

class AuthController extends GetxController {
  final ApiService _apiService = ApiService();
  final GetStorage _storage = GetStorage();

  // Observable variables
  var isLoading = false.obs;
  var isLoggedIn = false.obs;
  var user = Rxn<UserModel>();
  var token = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _checkToken();
  }

  // Check if token exists
  void _checkToken() {
    final savedToken = _storage.read('token');
    if (savedToken != null && savedToken.isNotEmpty) {
      token.value = savedToken;
      isLoggedIn.value = true;
      _getUserProfile();
    }
  }

  // Login
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    try {
      isLoading.value = true;
      final response = await _apiService.post(
        endpoint: AppConstants.loginEndpoint,
        data: {
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        token.value = data['token'] ?? '';
        _storage.write('token', token.value);
        isLoggedIn.value = true;
        _getUserProfile();
        return true;
      }
      return false;
    } catch (e) {
      Get.snackbar('Error', 'Login failed: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Registration
  Future<bool> signUp({
    required String email,
    required String firstName,
    required String lastName,
    required String mobile,
    required String password,
  }) async {
    try {
      isLoading.value = true;
      final response = await _apiService.post(
        endpoint: AppConstants.registrationEndpoint,
        data: {
          'email': email,
          'firstName': firstName,
          'lastName': lastName,
          'mobile': mobile,
          'password': password,
          'photo': '', // API might require this
        },
      );

      if (response.statusCode == 200) {
        return true;
      }
      return false;
    } catch (e) {
      Get.snackbar('Error', 'Registration failed: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Verify Email
  Future<bool> verifyEmail(String email) async {
    try {
      isLoading.value = true;
      final response = await _apiService.get(
        endpoint: '${AppConstants.emailVerificationEndpoint}/$email',
      );
      if (response.statusCode == 200 && response.data['status'] == 'success') {
        return true;
      }
      return false;
    } catch (e) {
      Get.snackbar('Error', 'Email verification failed: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Verify PIN
  Future<bool> verifyPin(String email, String pin) async {
    try {
      isLoading.value = true;
      final response = await _apiService.get(
        endpoint: '${AppConstants.pinVerificationEndpoint}/$email/$pin',
      );
      if (response.statusCode == 200 && response.data['status'] == 'success') {
        return true;
      }
      return false;
    } catch (e) {
      Get.snackbar('Error', 'PIN verification failed: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Set Password
  Future<bool> setPassword({
    required String email,
    required String pin,
    required String password,
  }) async {
    try {
      isLoading.value = true;
      final response = await _apiService.post(
        endpoint: AppConstants.setPasswordEndpoint,
        data: {
          'email': email,
          'OTP': pin,
          'password': password,
        },
      );
      if (response.statusCode == 200 && response.data['status'] == 'success') {
        return true;
      }
      return false;
    } catch (e) {
      Get.snackbar('Error', 'Password reset failed: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Get User Profile
  Future<bool> _getUserProfile() async {
    try {
      final response = await _apiService.get(
        endpoint: AppConstants.profileDetailsEndpoint,
        token: token.value,
      );

      if (response.statusCode == 200 && response.data['status'] == 'success') {
        final dataList = response.data['data'] as List;
        if (dataList.isNotEmpty) {
          user.value = UserModel.fromJson(dataList[0]);
          return true;
        }
      }
      return false;
    } catch (e) {
      print('Error getting profile: $e');
      return false;
    }
  }

  // Logout
  void logout() {
    token.value = '';
    user.value = null;
    isLoggedIn.value = false;
    _storage.remove('token');
    Get.offAllNamed('/login');
  }

  // Update Profile
  Future<bool> updateProfile({
    required String firstName,
    required String lastName,
    required String mobile,
    String? password,
    String? photo,
  }) async {
    try {
      isLoading.value = true;
      final Map<String, dynamic> data = {
        'firstName': firstName,
        'lastName': lastName,
        'mobile': mobile,
      };
      if (password != null && password.isNotEmpty) {
        data['password'] = password;
      }
      if (photo != null && photo.isNotEmpty) {
        data['photo'] = photo;
      }

      final response = await _apiService.post(
        endpoint: AppConstants.profileUpdateEndpoint,
        token: token.value,
        data: data,
      );

      if (response.statusCode == 200 && response.data['status'] == 'success') {
        _getUserProfile(); // Refresh profile
        Get.snackbar('Success', 'Profile updated successfully');
        return true;
      }
      return false;
    } catch (e) {
      Get.snackbar('Error', 'Profile update failed: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}
