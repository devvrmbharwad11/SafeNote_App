import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../Data/Controllers/AuthController.dart';
import '../../Service/LoggerService.dart';
import 'Widget/CustomButton.dart';
import 'Widget/CustomListTile.dart';
import 'Widget/CustomTextField.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.find<AuthController>();
    final LoggerService loggerService = Get.find<LoggerService>();
    final changePinFormKey = GlobalKey<FormState>();
    final oldPinController = TextEditingController();
    final newPinController = TextEditingController();
    final confirmNewPinController = TextEditingController();
    final pinChangeError = ''.obs;

    return Scaffold(
      appBar: AppBar(title: Text('settings'.tr)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomListTile(
              title: 'change_pin'.tr,
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                pinChangeError.value = '';
                Get.dialog(
                  AlertDialog(
                    title: Text('change_pin'.tr),
                    content: Form(
                      key: changePinFormKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Obx(
                                () => CustomTextField(
                              controller: oldPinController,
                              labelText: 'old_pin'.tr,
                              prefixIcon: Icons.lock,
                              obscureText: !authController.showOldPin.value,
                              onToggleVisibility:
                              authController.toggleShowOldPin,
                              keyboardType: TextInputType.number,
                              maxLength: 6,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          Obx(
                                () => CustomTextField(
                              controller: newPinController,
                              labelText: 'new_pin'.tr,
                              prefixIcon: Icons.lock,
                              obscureText: !authController.showNewPin.value,
                              onToggleVisibility:
                              authController.toggleShowNewPin,
                              keyboardType: TextInputType.number,
                              maxLength: 6,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          Obx(
                                () => CustomTextField(
                              controller: confirmNewPinController,
                              labelText: 'confirm_new_pin'.tr,
                              prefixIcon: Icons.lock,
                              obscureText:
                              !authController.showConfirmNewPin.value,
                              onToggleVisibility:
                              authController.toggleShowConfirmNewPin,
                              keyboardType: TextInputType.number,
                              maxLength: 6,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                            ),
                          ),
                          Obx(
                                () => pinChangeError.value.isNotEmpty
                                ? Padding(
                              padding: const EdgeInsets.only(top: 16.0),
                              child: Text(
                                pinChangeError.value,
                                style: const TextStyle(color: Colors.red),
                                textAlign: TextAlign.center,
                              ),
                            )
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Get.back(),
                        child: Text('cancel'.tr),
                      ),
                      CustomButton(
                        text: 'change_pin_button'.tr,
                        onPressed: () {
                          if (changePinFormKey.currentState!.validate()) {
                            authController.changePin(
                              oldPinController.text.trim(),
                              newPinController.text.trim(),
                              confirmNewPinController.text.trim(),
                              onError: (error) {
                                pinChangeError.value = error;
                                loggerService.warning(
                                  'PIN change failed: $error',
                                );
                              },
                            );
                            if (pinChangeError.value.isEmpty) {
                              oldPinController.clear();
                              newPinController.clear();
                              confirmNewPinController.clear();
                              loggerService.debug(
                                'PIN changed successfully from settings',
                              );
                              Get.back();
                            }
                          }
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
            Obx(
                  () => SwitchListTile(
                title: Text('dark_mode'.tr),
                value: authController.themeMode.value == ThemeMode.dark,
                onChanged: (value) {
                  authController.toggleDarkMode(value);
                  loggerService.debug('Dark mode toggled to: $value');
                },
              ),
            ),
            CustomListTile(
              title: 'language'.tr,
              trailing: Obx(
                    () => DropdownButton<Locale>(
                  value: authController.locale.value,
                  items: const [
                    DropdownMenuItem(
                      value: Locale('en', 'US'),
                      child: Text('English'),
                    ),
                    DropdownMenuItem(
                      value: Locale('hi', 'IN'),
                      child: Text('हिंदी'),
                    ),
                    DropdownMenuItem(
                      value: Locale('gu', 'IN'),
                      child: Text('ગુજરાતી'),
                    ),
                  ],
                  onChanged: (newLocale) {
                    if (newLocale != null) {
                      authController.changeLanguage(newLocale);
                      loggerService.debug(
                        'Language changed to: ${newLocale.languageCode}',
                      );
                    }
                  },
                ),
              ),
            ),
            CustomListTile(
              title: 'about_app'.tr,
              trailing: const Icon(Icons.info_outline),
              onTap: () {
                Get.dialog(
                  AlertDialog(
                    title: Text('about_app'.tr),
                    content: Text('app_version'.tr),
                    actions: [
                      TextButton(
                        onPressed: () {
                          loggerService.debug('About app dialog closed');
                          Get.back();
                        },
                        child: Text('ok'.tr),
                      ),
                    ],
                  ),
                );
              },
            ),
            CustomListTile(
              title: 'customer_service'.tr,
              trailing: const Icon(Icons.email),
              onTap: () {
                authController.sendSupportEmail();
                loggerService.debug('Customer service email initiated');
              },
            ),
          ],
        ),
      ),
    );
  }
}