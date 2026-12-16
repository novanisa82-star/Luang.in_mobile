import '../../core/config/api_config.dart';
import '../../core/services/api_service.dart';
import '../../core/services/storage_service.dart';
import '../models/user_model.dart';

class AuthProvider {
  final ApiService apiService;
  final StorageService storageService;

  AuthProvider({
    required this.apiService,
    required this.storageService,
  });

  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    String? whatsapp,
    String? domisili,
  }) async {
    final response = await apiService.post(
      ApiConfig.register,
      {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
        'whatsapp': whatsapp,
        'domisili': domisili,
      },
    );

    await _saveAuth(response);

    return UserModel.fromJson(
      Map<String, dynamic>.from(response['user'] as Map),
    );
  }

  Future<Map<String, dynamic>> getCaptcha() async {
    return await apiService.get(ApiConfig.captcha);
  }

  Future<void> verifyCaptcha({
    required String captchaToken,
    required String captchaAnswer,
  }) async {
    await apiService.post(
      ApiConfig.verifyCaptcha,
      {
        'captcha_token': captchaToken,
        'captcha_answer': captchaAnswer,
      },
    );
  }

  Future<UserModel> login({
    required String email,
    required String password,
    String? captchaToken,
    String? captchaAnswer,
  }) async {
    final response = await apiService.post(
      ApiConfig.login,
      {
        'email': email,
        'password': password,
        if (captchaToken != null) 'captcha_token': captchaToken,
        if (captchaAnswer != null) 'captcha_answer': captchaAnswer,
      },
    );

    await _saveAuth(response);

    return UserModel.fromJson(
      Map<String, dynamic>.from(response['user'] as Map),
    );
  }

  Future<Map<String, dynamic>> googleLogin({required String idToken}) async {
    final response = await apiService.post(
      ApiConfig.googleLogin,
      {
        'id_token': idToken,
      },
    );

    await _saveAuth(response);

    return response;
  }

  Future<UserModel> getProfile() async {
    final response = await apiService.getAuthenticated(ApiConfig.me);

    return UserModel.fromJson(
      Map<String, dynamic>.from(response['user'] as Map),
    );
  }

  Future<void> logout() async {
    try {
      await apiService.postAuthenticated(ApiConfig.logout, data: {});
    } finally {
      await storageService.clearAuth();
    }
  }

  Future<void> _saveAuth(Map<String, dynamic> response) async {
    final token = response['token']?.toString();

    if (token == null || token.isEmpty) {
      throw Exception('Token tidak ditemukan dari server.');
    }

    final user = Map<String, dynamic>.from(response['user'] as Map);

    await storageService.saveToken(token);
    await storageService.saveUser(user);
  }
}