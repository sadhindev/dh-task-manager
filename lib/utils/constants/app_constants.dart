class AppConstants {
  // API Base URL
  static const String baseUrl = 'https://task.teamrabbil.com/api/v1';

  // Auth Endpoints
  static const String loginEndpoint = '/login';
  static const String registrationEndpoint = '/registration';
  static const String emailVerificationEndpoint = '/RecoverVerifyEmail';
  static const String pinVerificationEndpoint = '/RecoverVerifyOTP';
  static const String setPasswordEndpoint = '/RecoverResetPass';

  // Task Endpoints
  static const String taskStatusCountEndpoint = '/taskStatusCount';
  static const String listTaskByStatusEndpoint = '/listTaskByStatus';
  static const String createTaskEndpoint = '/createTask';
  static const String updateTaskStatusEndpoint = '/updateTaskStatus';
  static const String deleteTaskEndpoint = '/deleteTask';

  // User Endpoints
  static const String profileDetailsEndpoint = '/profileDetails';
  static const String profileUpdateEndpoint = '/profileUpdate';

  // Timeout
  static const int timeout = 30000; // 30 seconds
}
