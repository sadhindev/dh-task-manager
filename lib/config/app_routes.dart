import 'package:get/get.dart';
import '../app/screens/auth/splash_screen.dart';
import '../app/screens/auth/login_screen.dart';
import '../app/screens/auth/sign_up_screen.dart';
import '../app/screens/auth/email_verification_screen.dart';
import '../app/screens/auth/pin_verification_screen.dart';
import '../app/screens/auth/set_password_screen.dart';
import '../app/screens/main_bottom_nav_screen.dart';
import '../app/screens/tasks/add_new_task_screen.dart';
import '../app/screens/profile/update_profile_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String signUp = '/sign-up';
  static const String emailVerification = '/email-verification';
  static const String pinVerification = '/pin-verification';
  static const String setPassword = '/set-password';
  static const String mainBottomNav = '/main-bottom-nav';
  static const String addNewTask = '/add-new-task';
  static const String updateProfile = '/update-profile';

  static List<GetPage> getPages = [
    GetPage(name: splash, page: () => const SplashScreen()),
    GetPage(name: login, page: () => const LoginScreen()),
    GetPage(name: signUp, page: () => const SignUpScreen()),
    GetPage(name: emailVerification, page: () => const EmailVerificationScreen()),
    GetPage(name: pinVerification, page: () => const PinVerificationScreen()),
    GetPage(name: setPassword, page: () => const SetPasswordScreen()),
    GetPage(name: mainBottomNav, page: () => const MainBottomNavScreen()),
    GetPage(name: addNewTask, page: () => const AddNewTaskScreen()),
    GetPage(name: updateProfile, page: () => const UpdateProfileScreen()),
  ];
}
