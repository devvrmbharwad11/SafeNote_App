import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:local_auth/local_auth.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../Service/CipherService.dart';
import '../../Service/DatabaseService.dart';
import '../../Ui/Screens/LoginScreen.dart';
import '../../Utils/Utils.dart';

class AuthController extends GetxController with WidgetsBindingObserver {
  final LocalAuthentication localAuth = LocalAuthentication();
  final CipherService cipherService = Get.find<CipherService>();
  final DatabaseService dbService = Get.find<DatabaseService>();

  var isAuthenticated = false.obs;
  var isPinSet = false.obs;
  var canUseBiometrics = false.obs;
  var pinError = ''.obs;
  var showPin = false.obs;
  var showConfirmPin = false.obs;
  var showOldPin = false.obs;
  var showNewPin = false.obs;
  var showConfirmNewPin = false.obs;

  final Rx<ThemeMode> themeMode = ThemeMode.light.obs;
  final Rx<Locale> locale = const Locale('en', 'US').obs;

  Timer? _autoLockTimer;
  String? _masterPin;
  String? _masterPinHash;
  static const Duration _inactivityTimeout = Duration(seconds: 60);

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _loadMasterPin();
    _checkBiometrics();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final theme = await dbService.getPreference('theme_mode');
    if (theme != null) {
      themeMode.value = theme == 'dark' ? ThemeMode.dark : ThemeMode.light;
    }

    final lang = await dbService.getPreference('language');
    if (lang != null) {
      switch (lang) {
        case 'hi_IN':
          locale.value = const Locale('hi', 'IN');
          break;
        case 'gu_IN':
          locale.value = const Locale('gu', 'IN');
          break;
        default:
          locale.value = const Locale('en', 'US');
      }
      Get.updateLocale(locale.value);
    }
  }

  Future<void> _saveThemePreference() async {
    await dbService.setPreference(
      'theme_mode',
      themeMode.value == ThemeMode.dark ? 'dark' : 'light',
    );
  }

  Future<void> _saveLanguagePreference() async {
    await dbService.setPreference('language', locale.value.toString());
  }

  Future<void> _checkBiometrics() async {
    final bool canCheck =
        await localAuth.canCheckBiometrics ||
        await localAuth.isDeviceSupported();
    canUseBiometrics.value = canCheck;
    if (canCheck) {
      final enrolled = await localAuth.getAvailableBiometrics();
      canUseBiometrics.value = enrolled.isNotEmpty;
    }
  }

  Future<void> _loadMasterPin() async {
    _masterPinHash = await dbService.getPreference('master_pin');
    isPinSet.value = _masterPinHash != null;
  }

  Future<void> _setMasterPinAsync(String pin) async {
    final pinHash = hashPin(pin);
    _masterPin = pin;
    _masterPinHash = pinHash;
    await dbService.setPreference('master_pin', pinHash);

    final encryptedPin = cipherService.encryptMasterPin(pin);
    await dbService.setPreference('encrypted_master_pin', encryptedPin);

    isAuthenticated.value = true;
    isPinSet.value = true;
    _startAutoLockTimer();
  }

  void setMasterPin(String pin, String confirmPin) {
    pinError.value = '';
    if (pin != confirmPin) {
      pinError.value = 'PINs do not match';
      return;
    }
    if (pin.isEmpty) {
      pinError.value = 'PIN cannot be empty';
      return;
    }
    if (!RegExp(r'^\d+$').hasMatch(pin)) {
      pinError.value = 'Only digits allowed';
      return;
    }
    if (pin.length < 4 || pin.length > 6) {
      pinError.value = 'PIN must be 4-6 digits';
      return;
    }
    _setMasterPinAsync(pin);
  }

  void authenticateWithPin(String pin) {
    pinError.value = '';
    if (pin.isEmpty) {
      pinError.value = 'PIN cannot be empty';
      return;
    }
    if (!RegExp(r'^\d+$').hasMatch(pin)) {
      pinError.value = 'Only digits allowed';
      return;
    }
    if (pin.length < 4 || pin.length > 6) {
      pinError.value = 'PIN must be 4-6 digits';
      return;
    }

    final inputPinHash = hashPin(pin);
    if (_masterPinHash != null && inputPinHash == _masterPinHash) {
      _masterPin = pin;
      isAuthenticated.value = true;
      _startAutoLockTimer();
    } else {
      pinError.value = 'Invalid PIN';
    }
  }

  Future<void> authenticateWithBiometrics() async {
    if (!canUseBiometrics.value) {
      pinError.value = 'Biometrics not available';
      return;
    }

    final bool didAuthenticate = await localAuth.authenticate(
      localizedReason: 'Authenticate to access app',
      options: const AuthenticationOptions(
        stickyAuth: true,
        biometricOnly: true,
      ),
    );

    if (didAuthenticate) {
      final encryptedPin = await dbService.getPreference(
        'encrypted_master_pin',
      );
      if (encryptedPin != null && encryptedPin.isNotEmpty) {
        _masterPin = cipherService.decryptMasterPin(encryptedPin);
        if (_masterPin != null && _masterPin!.isNotEmpty) {
          isAuthenticated.value = true;
          _startAutoLockTimer();
        } else {
          pinError.value = 'Biometric auth error';
        }
      } else {
        pinError.value = 'Biometrics need setup first';
        Get.to(() => const LoginScreen(isInitialSetup: false));
      }
    } else {
      pinError.value = 'Biometric authentication failed';
    }
  }

  void lock() {
    isAuthenticated.value = false;
    _cancelAutoLockTimer();
  }

  void _startAutoLockTimer() {
    _cancelAutoLockTimer();
    _autoLockTimer = Timer(_inactivityTimeout, () {
      if (isAuthenticated.value) lock();
    });
  }

  void resetAutoLockTimer() {
    if (isAuthenticated.value) _startAutoLockTimer();
  }

  void _cancelAutoLockTimer() {
    _autoLockTimer?.cancel();
    _autoLockTimer = null;
  }

  String? getMasterPin() => _masterPin;

  Future<void> changePin(
    String oldPin,
    String newPin,
    String confirmNewPin, {
    required Function(String) onError,
  }) async {
    final inputOldPinHash = hashPin(oldPin);
    if (_masterPinHash != null && inputOldPinHash == _masterPinHash) {
      if (newPin == confirmNewPin) {
        if (newPin.isEmpty) {
          onError('PIN cannot be empty');
          return;
        }
        if (!RegExp(r'^\d+$').hasMatch(newPin)) {
          onError('Only digits allowed');
          return;
        }
        if (newPin.length < 4 || newPin.length > 6) {
          onError('PIN must be 4-6 digits');
          return;
        }
        await _setMasterPinAsync(newPin);
      } else {
        onError('PINs do not match');
      }
    } else {
      onError('Old PIN incorrect');
    }
  }

  void toggleDarkMode(bool isDark) {
    themeMode.value = isDark ? ThemeMode.dark : ThemeMode.light;
    Get.changeThemeMode(themeMode.value);
    _saveThemePreference();
  }

  void changeLanguage(Locale newLocale) {
    locale.value = newLocale;
    Get.updateLocale(newLocale);
    _saveLanguagePreference();
  }


  String? _encodeQueryParameters(Map<String, String> object) {
    return object.entries
        .map((MapEntry<String, String> element) =>
    '${Uri.encodeComponent(element.key)}=${Uri.encodeComponent(element.value)}')
        .join('&');
  }

  void sendSupportEmail() async {
    var url = Uri(
      scheme: "mailto",
      path: 'dev.viram11@gmail.com',
      query: _encodeQueryParameters(<String, String>{
        "subject": "Support Request for EasySafe",
        "body": "Please describe your issue",
      }),
    );

    launchUrl(url);
  }



  void toggleShowPin() {
    showPin.value = !showPin.value;
  }

  void toggleShowConfirmPin() {
    showConfirmPin.value = !showConfirmPin.value;
  }

  void toggleShowOldPin() {
    showOldPin.value = !showOldPin.value;
  }

  void toggleShowNewPin() {
    showNewPin.value = !showNewPin.value;
  }

  void toggleShowConfirmNewPin() {
    showConfirmNewPin.value = !showConfirmNewPin.value;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      resetAutoLockTimer();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      if (isAuthenticated.value) lock();
    }
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _cancelAutoLockTimer();
    super.onClose();
  }
}