import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../data/providers/auth_provider.dart';
import '../../../utils/app_snackbar.dart';
import 'package:luang_in/core/config/api_config.dart';

class AuthController extends GetxController {
  final AuthProvider authProvider;

  AuthController(this.authProvider);

  final isLoading = false.obs;
  final obscurePassword = true.obs;
  final obscureConfirmPassword = true.obs;

  final nameController = TextEditingController();
  final loginEmailController = TextEditingController();
  final loginPasswordController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final whatsappController = TextEditingController();
  final domisiliController = TextEditingController();
  final captchaController = TextEditingController();

  // State CAPTCHA
  final captchaToken = ''.obs;
  final captchaCode = ''.obs;
  final isLoadingCaptcha = false.obs;
  final requireLoginCaptcha = false.obs;
  int _failedLoginAttempts = 0;

  @override
  void onInit() {
    super.onInit();
    loadCaptcha();
  }

  Future<void> loadCaptcha() async {
    try {
      isLoadingCaptcha.value = true;
      captchaController.clear();
      final res = await authProvider.getCaptcha();
      captchaToken.value = res['captcha_token']?.toString() ?? '';
      captchaCode.value = res['captcha_code']?.toString() ?? '';
    } catch (e) {
      debugPrint('⚠️ [CAPTCHA] Gagal memuat kode CAPTCHA: $e');
    } finally {
      isLoadingCaptcha.value = false;
    }
  }

  bool _isValidEmail(String email) {
    return RegExp(
      r'^[\w.!#$%&’*+/=?^`{|}~-]+@[\w-]+(\.[\w-]+)+$',
    ).hasMatch(email);
  }

  Future<void> login() async {
    final email = loginEmailController.text.trim();
    final password = loginPasswordController.text;

    debugPrint('==================================================');
    debugPrint('🚀 [AUTH LOGIN TRIGGERED]');
    debugPrint('📧 Email Input: "$email"');
    debugPrint('🔑 Password length: ${password.length} karakter');
    debugPrint('🌐 Target Endpoint: ${ApiConfig.login}');
    debugPrint('==================================================');

    if (email.isEmpty || password.isEmpty) {
      debugPrint('⚠️ [LOGIN DIBATALKAN] Email atau password kosong.');
      AppSnackbar.warning('Perhatian', 'Email dan kata sandi wajib diisi.');
      return;
    }

    if (!_isValidEmail(email)) {
      debugPrint('⚠️ [LOGIN DIBATALKAN] Format email tidak valid: "$email"');
      AppSnackbar.warning('Perhatian', 'Format alamat email belum sesuai.');
      return;
    }

    if (requireLoginCaptcha.value) {
      if (captchaController.text.trim().isEmpty) {
        AppSnackbar.warning(
          'Verifikasi Keamanan',
          'Silakan masukkan 5 kode CAPTCHA terlebih dahulu.',
        );
        return;
      }
    }

    try {
      isLoading.value = true;

      debugPrint('⏳ [MENGIRIM REQUEST KE BACKEND...]');
      final user = await authProvider.login(
        email: email,
        password: password,
        captchaToken: requireLoginCaptcha.value ? captchaToken.value : null,
        captchaAnswer: requireLoginCaptcha.value
            ? captchaController.text.trim()
            : null,
      );

      _failedLoginAttempts = 0;
      requireLoginCaptcha.value = false;
      captchaController.clear();

      debugPrint('🎉 [LOGIN BERHASIL!] User: ${user.name} (${user.email})');
      Get.offAllNamed('/main');
    } catch (e, stack) {
      debugPrint('❌ [LOGIN GAGAL - DETAIL ERROR]');
      debugPrint('⚠️ Pesan Error: $e');
      debugPrint('🔍 Tipe Error: ${e.runtimeType}');
      debugPrint('📜 Stack Trace singkat:\n$stack');

      _failedLoginAttempts++;
      final errLower = e.toString().toLowerCase();
      if (_failedLoginAttempts >= 3 || errLower.contains('captcha')) {
        requireLoginCaptcha.value = true;
        loadCaptcha();
      }

      AppSnackbar.showError(
        e,
        title: 'Gagal Masuk',
        defaultMessage:
            'Email atau kata sandi tidak sesuai. Silakan periksa kembali.',
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> register() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;
    final confirmPassword = confirmPasswordController.text;

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      AppSnackbar.warning(
        'Perhatian',
        'Nama lengkap, email, dan kata sandi wajib diisi.',
      );
      return;
    }

    if (!_isValidEmail(email)) {
      AppSnackbar.warning('Perhatian', 'Format alamat email belum sesuai.');
      return;
    }

    if (password.length < 8) {
      AppSnackbar.warning(
        'Perhatian',
        'Kata sandi minimal terdiri dari 8 karakter.',
      );
      return;
    }

    if (password != confirmPassword) {
      AppSnackbar.warning('Perhatian', 'Konfirmasi kata sandi tidak cocok.');
      return;
    }

    final captchaAns = captchaController.text.trim();
    if (captchaAns.isEmpty) {
      AppSnackbar.warning(
        'Verifikasi Keamanan',
        'Silakan masukkan 5 kode CAPTCHA terlebih dahulu.',
      );
      return;
    }

    try {
      isLoading.value = true;
      await authProvider.verifyCaptcha(
        captchaToken: captchaToken.value,
        captchaAnswer: captchaAns,
      );
      captchaController.clear();
      loadCaptcha();

      Get.toNamed(
        '/skill-profile',
        arguments: {
          'name': name,
          'email': email,
          'password': password,
          'password_confirmation': confirmPassword,
        },
      );
    } catch (e) {
      loadCaptcha();
      AppSnackbar.showError(
        e,
        title: 'Verifikasi Gagal',
        defaultMessage: 'Kode CAPTCHA tidak sesuai. Silakan coba lagi.',
      );
    } finally {
      isLoading.value = false;
    }
  }

  void togglePassword() {
    obscurePassword.toggle();
  }

  void toggleConfirmPassword() {
    obscureConfirmPassword.toggle();
  }

  static bool _googleInitialized = false;

  Future<void> loginWithGoogle() async {
    try {
      isLoading.value = true;

      if (!_googleInitialized) {
        await GoogleSignIn.instance.initialize(
          serverClientId:
              '264994462422-dkmv393jdv6hm7fs15ddl0unj1trh779.apps.googleusercontent.com',
        );
        _googleInitialized = true;
      }

      final GoogleSignInAccount account = await GoogleSignIn.instance
          .authenticate();
      final String? idToken = account.authentication.idToken;

      if (idToken == null || idToken.isEmpty) {
        throw Exception('Token Google tidak ditemukan.');
      }

      await FirebaseAuth.instance.signInWithCredential(
        GoogleAuthProvider.credential(idToken: idToken),
      );

      await authProvider.googleLogin(idToken: idToken);

      AppSnackbar.success('Login Berhasil', 'Selamat datang di Luang.In!');
      Get.offAllNamed('/main');
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return;
      }
      AppSnackbar.error(
        'Gagal Masuk Google',
        e.description ?? 'Autentikasi Google dibatalkan atau gagal.',
      );
    } catch (e) {
      AppSnackbar.showError(
        e,
        title: 'Gagal Masuk Google',
        defaultMessage: 'Tidak dapat masuk dengan Google. Silakan coba lagi.',
      );
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    loginEmailController.dispose();
    loginPasswordController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    whatsappController.dispose();
    domisiliController.dispose();
    captchaController.dispose();

    super.onClose();
  }
}
