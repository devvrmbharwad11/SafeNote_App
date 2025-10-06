import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../Data/Controllers/AuthController.dart';
import 'Widget/CustomButton.dart';
import 'Widget/CustomTextField.dart';

class LoginScreen extends StatelessWidget {
  final bool isInitialSetup;
  const LoginScreen({required this.isInitialSetup, super.key});

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.find<AuthController>();
    final pinController = TextEditingController();
    final confirmPinController = TextEditingController();

    return Scaffold(
      appBar: AppBar(title: Text(isInitialSetup ? 'set_pin'.tr : 'unlock'.tr)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Obx(
                  () => CustomTextField(
                controller: pinController,
                labelText: 'enter_pin'.tr,
                prefixIcon: Icons.lock,
                obscureText: !authController.showPin.value,
                onToggleVisibility: authController.toggleShowPin,
                keyboardType: TextInputType.number,
                maxLength: 6,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
            ),
            if (isInitialSetup) ...[
              const SizedBox(height: 16),
              Obx(
                    () => CustomTextField(
                  controller: confirmPinController,
                  labelText: 'confirm_pin'.tr,
                  prefixIcon: Icons.lock,
                  obscureText: !authController.showConfirmPin.value,
                  onToggleVisibility: authController.toggleShowConfirmPin,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
              ),
            ],
            const SizedBox(height: 16),
            Obx(
                  () => authController.pinError.value.isNotEmpty
                  ? Text(
                authController.pinError.value,
                style: const TextStyle(color: Colors.red),
              )
                  : const SizedBox.shrink(),
            ),
            const SizedBox(height: 16),
            CustomButton(
              text: isInitialSetup ? 'set_button'.tr : 'unlock_button'.tr,
              onPressed: () {
                if (isInitialSetup) {
                  authController.setMasterPin(
                    pinController.text,
                    confirmPinController.text,
                  );
                } else {
                  authController.authenticateWithPin(pinController.text);
                }
              },
            ),
            if (!isInitialSetup && authController.canUseBiometrics.value) ...[
              const SizedBox(height: 16),
              CustomButton(
                text: 'use_biometric'.tr,
                onPressed: authController.authenticateWithBiometrics,
              ),
            ],
          ],
        ),
      ),
    );
  }
}