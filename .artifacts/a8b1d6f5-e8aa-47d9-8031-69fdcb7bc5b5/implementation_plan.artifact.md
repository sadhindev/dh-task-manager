# Implementation Plan - Task Manager UI

Implement all screens for the Task Manager app as shown in the provided image. The app will use GetX for state management and navigation, adhering to the existing architecture.

## User Review Required

> [!IMPORTANT]
> The image shows a bottom navigation with "Tasks", "Categories", "Calendar", and "Profile". However, the existing `TaskController` is structured around task statuses (Pending, In Progress, Completed). I will align the UI with the controller's logic while keeping the visual style of the image.

> [!NOTE]
> I will use a custom PIN input implementation to avoid adding new dependencies, or I can add `pin_code_fields` if you prefer. For now, I'll assume standard Flutter widgets.

## Proposed Changes

### Configuration & Navigation

#### [NEW] [app_routes.dart](file:///E:/task_manager_with_complete/lib/config/app_routes.dart)
Define all route names and the `GetPage` list for navigation.

#### [MODIFY] [main.dart](file:///E:/task_manager_with_complete/lib/main.dart)
Update `GetMaterialApp` to use the new routing system and set the initial route to Splash.

---

### Reusable Widgets

#### [NEW] [screen_background.dart](file:///E:/task_manager_with_complete/lib/app/widgets/screen_background.dart)
A common background widget with the pattern shown in the image.

#### [NEW] [task_card.dart](file:///E:/task_manager_with_complete/lib/app/widgets/task_card.dart)
A reusable card for displaying task details (Title, Description, Date, Status, Edit/Delete).

#### [NEW] [summary_card.dart](file:///E:/task_manager_with_complete/lib/app/widgets/summary_card.dart)
The top cards showing counts for different task statuses.

#### [NEW] [profile_summary_app_bar.dart](file:///E:/task_manager_with_complete/lib/app/widgets/profile_summary_app_bar.dart)
A reusable app bar that shows the user's profile info.

---

### Auth Screens

#### [NEW] [splash_screen.dart](file:///E:/task_manager_with_complete/lib/app/screens/auth/splash_screen.dart)
Initial screen with logo and branding.

#### [NEW] [login_screen.dart](file:///E:/task_manager_with_complete/lib/app/screens/auth/login_screen.dart)
Login form with email, password, and links to registration/forgot password.

#### [NEW] [sign_up_screen.dart](file:///E:/task_manager_with_complete/lib/app/screens/auth/sign_up_screen.dart)
Registration form with all required fields.

#### [NEW] [email_verification_screen.dart](file:///E:/task_manager_with_complete/lib/app/screens/auth/email_verification_screen.dart)
First step of password recovery.

#### [NEW] [pin_verification_screen.dart](file:///E:/task_manager_with_complete/lib/app/screens/auth/pin_verification_screen.dart)
Second step of password recovery (OTP input).

#### [NEW] [set_password_screen.dart](file:///E:/task_manager_with_complete/lib/app/screens/auth/set_password_screen.dart)
Final step of password recovery to set a new password.

---

### Task Screens

#### [NEW] [main_bottom_nav_screen.dart](file:///E:/task_manager_with_complete/lib/app/screens/main_bottom_nav_screen.dart)
Wrapper screen with `BottomNavigationBar` to switch between task views and profile.

#### [NEW] [new_task_screen.dart](file:///E:/task_manager_with_complete/lib/app/screens/tasks/new_task_screen.dart)
Shows all tasks (summary cards + list) and a FAB to add new ones.

#### [NEW] [add_new_task_screen.dart](file:///E:/task_manager_with_complete/lib/app/screens/tasks/add_new_task_screen.dart)
Form to create a new task.

#### [NEW] [task_status_screen.dart](file:///E:/task_manager_with_complete/lib/app/screens/tasks/task_status_screen.dart)
A generic screen used for Pending, In Progress, and Completed task lists.

#### [NEW] [update_profile_screen.dart](file:///E:/task_manager_with_complete/lib/app/screens/profile/update_profile_screen.dart)
Screen to view and update user profile details.

## Verification Plan

### Manual Verification
- Navigate through the entire flow: Splash -> Login -> Sign Up.
- Verify forgot password flow: Email -> PIN -> Set Password.
- Test Task operations: Create task, view list, update status (via TaskCard), delete task.
- Check responsive behavior of the `ScreenBackground` and `TaskCard`.
- Verify the `BottomNavigationBar` switches correctly between different task status screens.
