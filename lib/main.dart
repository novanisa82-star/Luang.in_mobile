import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:luang_in/core/services/storage_service.dart';
import 'package:luang_in/core/services/saved_jobs_service.dart';
import 'package:luang_in/core/services/api_service.dart';
import 'package:luang_in/modules/ai_chat/controllers/ai_chat_controller.dart';
import 'package:luang_in/modules/ai_chat/screens/ai_chat_screen.dart';
import 'package:luang_in/modules/auth/bindings/auth_binding.dart';
import 'package:luang_in/modules/auth/screens/login_screen.dart';
import 'package:luang_in/modules/auth/screens/register_screen.dart';
import 'package:luang_in/modules/main/screens/main_screen.dart';
import 'package:luang_in/modules/onboarding/screens/onboarding_screen.dart';
import 'package:luang_in/modules/onboarding/screens/skill_profile_screen.dart';
import 'package:luang_in/modules/onboarding/screens/splash_screen.dart';
import 'package:luang_in/modules/riwayat/services/riwayat_service.dart';
import 'package:luang_in/utils/pallete_color.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('⚠️ [FIREBASE] Gagal inisialisasi Firebase: $e');
  }

  // Load environment variables dari file .env
  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    debugPrint('⚠️ [DOTENV] Gagal memuat berkas .env: $e');
  }

  await GetStorage.init();

  Get.put<StorageService>(
    StorageService(),
    permanent: true,
  );

  Get.put<ApiService>(
    ApiService(Get.find<StorageService>()),
    permanent: true,
  );

  Get.put<RiwayatService>(
    RiwayatService(),
    permanent: true,
  );

  Get.put<SavedJobsService>(
    SavedJobsService(),
    permanent: true,
  );

  Get.put<AiChatController>(
    AiChatController(),
    permanent: true,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Luang.In',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: PalleteColor.primaryPurple,
        ),
        textTheme: ThemeData.light().textTheme,
      ),
      home: const SplashScreen(),
      getPages: [
        GetPage(
          name: '/',
          page: () => const SplashScreen(),
        ),
        GetPage(
          name: '/onboarding1',
          page: () => const OnboardingScreen(),
        ),
        GetPage(
          name: '/LoginScreen',
          page: () => LoginScreen(),
          binding: AuthBinding(),
        ),
        GetPage(
          name: '/login',
          page: () => LoginScreen(),
          binding: AuthBinding(),
        ),
        GetPage(
          name: '/register',
          page: () => RegisterScreen(),
          binding: AuthBinding(),
        ),
        GetPage(
          name: '/skill-profile',
          page: () => SkillProfileScreen(),
        ),
        GetPage(
          name: '/main',
          page: () => MainScreen(),
        ),
        GetPage(
          name: '/MainScreen',
          page: () => MainScreen(),
        ),
        GetPage(
          name: '/ai-chat',
          page: () => AiChatScreen(),
        ),
      ],
      unknownRoute: GetPage(
        name: '/not-found',
        page: () => const SplashScreen(),
      ),
    );
  }
}