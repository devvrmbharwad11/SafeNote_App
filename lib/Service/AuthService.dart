import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../Data/Controllers/AuthController.dart';
import '../Ui/Screens/HomeSceen.dart';
import '../Ui/Screens/LoginScreen.dart';

class AuthService extends StatelessWidget {
  const AuthService({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.find<AuthController>();

    return Obx(() {
      if (!authController.isPinSet.value) {
        return const LoginScreen(isInitialSetup: true);
      } else if (!authController.isAuthenticated.value) {
        return const LoginScreen(isInitialSetup: false);
      } else {
        authController.resetAutoLockTimer();
        return const HomeScreen();
      }
    });
  }
}