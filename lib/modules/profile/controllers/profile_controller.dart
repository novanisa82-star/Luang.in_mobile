import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:luang_in/core/services/api_service.dart';
import 'package:luang_in/data/models/user_model.dart';
import 'package:luang_in/core/config/api_config.dart';
import 'package:luang_in/utils/app_snackbar.dart';

class ProfileController extends GetxController {
  final ApiService apiService = Get.find<ApiService>();
  final ImagePicker imagePicker = ImagePicker();

  final user = Rxn<UserModel>();

  final userName = ''.obs;
  final userEmail = ''.obs;
  final userWhatsapp = ''.obs;
  final userDomisili = ''.obs;
  final fotoProfil = ''.obs;
  final nik = ''.obs;
  final statusVerifikasiKtp = 'belum'.obs;
  final alasanPenolakanKtp = ''.obs;

  final isLoading = false.obs;
  final isUploadingPhoto = false.obs;
  final isUploadingKtp = false.obs;
  final isSaving = false.obs;
  final isChangingPassword = false.obs;

  final selectedKtpPath = RxnString();

  final nameController = TextEditingController();
  final whatsappController = TextEditingController();
  final domisiliController = TextEditingController();
  final nikController = TextEditingController();

  final currentPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    loadProfile();
  }

  @override
  void onClose() {
    nameController.dispose();
    whatsappController.dispose();
    domisiliController.dispose();
    nikController.dispose();
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }

  Future<void> loadProfile() async {
    try {
      isLoading.value = true;

      final response = await apiService.getAuthenticated(
        '${ApiConfig.baseUrl}/mobile/me',
      );
      final data = response['user'];

      if (data is Map<String, dynamic>) {
        _setUser(UserModel.fromJson(data));
      }
    } catch (e) {
      AppSnackbar.showError(
        e,
        title: 'Gagal Memuat Profil',
        defaultMessage: 'Tidak dapat memuat informasi profil. Silakan coba kembali.',
      );
    } finally {
      isLoading.value = false;
    }
  }

  void _setUser(UserModel data) {
    user.value = data;
    userName.value = data.name;
    userEmail.value = data.email;
    userWhatsapp.value = data.whatsapp ?? '';
    userDomisili.value = data.domisili ?? '';
    fotoProfil.value = data.fotoProfil ?? '';
    nik.value = data.nik ?? '';
    statusVerifikasiKtp.value = data.statusVerifikasiKtp;
    alasanPenolakanKtp.value = data.alasanPenolakanKtp ?? '';

    nameController.text = data.name;
    whatsappController.text = data.whatsapp ?? '';
    domisiliController.text = data.domisili ?? '';
    if (nikController.text.isEmpty && (data.nik ?? '').isNotEmpty) {
      nikController.text = data.nik!;
    }
  }

  String get ktpStatusLabel {
    switch (statusVerifikasiKtp.value.toLowerCase()) {
      case 'terverifikasi':
        return 'Terverifikasi';
      case 'menunggu':
        return 'Menunggu verifikasi';
      case 'ditolak':
        return 'Ditolak - unggah ulang';
      default:
        return 'Belum diverifikasi';
    }
  }

  Future<void> pickKtpImage(ImageSource source) async {
    try {
      final pickedFile = await imagePicker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1600,
        maxHeight: 1600,
      );
      if (pickedFile != null) {
        selectedKtpPath.value = pickedFile.path;
      }
    } catch (e) {
      AppSnackbar.showError(
        e,
        title: 'Gagal Memilih Foto',
        defaultMessage: 'Tidak dapat memilih foto KTP.',
      );
    }
  }

  Future<bool> submitKtpVerification() async {
    final cleanNik = nikController.text.trim();
    if (!RegExp(r'^\d{16}$').hasMatch(cleanNik)) {
      AppSnackbar.warning('Perhatian', 'NIK harus terdiri dari 16 digit angka.');
      return false;
    }
    if (selectedKtpPath.value == null || selectedKtpPath.value!.isEmpty) {
      AppSnackbar.warning('Perhatian', 'Silakan pilih foto KTP terlebih dahulu.');
      return false;
    }

    try {
      isUploadingKtp.value = true;
      final response = await apiService.postMultipartAuthenticated(
        ApiConfig.ktp,
        fields: {'nik': cleanNik},
        filePath: selectedKtpPath.value,
        fileFieldName: 'foto_ktp',
      );

      final data = response['user'];
      if (data is Map<String, dynamic>) {
        _setUser(UserModel.fromJson(data));
      } else {
        await loadProfile();
      }
      selectedKtpPath.value = null;

      AppSnackbar.success(
        'KTP Terkirim',
        response['message']?.toString() ??
            'Dokumen KTP berhasil dikirim dan menunggu verifikasi.',
      );
      return true;
    } catch (e) {
      AppSnackbar.showError(
        e,
        title: 'Gagal Mengirim KTP',
        defaultMessage: 'Tidak dapat mengunggah dokumen KTP. Silakan coba lagi.',
      );
      return false;
    } finally {
      isUploadingKtp.value = false;
    }
  }

  String get initials {
    final name = userName.value.trim();

    if (name.isEmpty) return 'U';

    final parts = name.split(RegExp(r'\s+'));

    if (parts.length == 1) {
      return parts.first[0].toUpperCase();
    }

    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String? get photoUrl {
    final path = fotoProfil.value.trim();

    if (path.isEmpty) return null;

    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }

    final baseUrl = ApiConfig.baseUrl.replaceFirst(RegExp(r'/api/?$'), '');

    return '$baseUrl/storage/${path.replaceFirst(RegExp(r'^/'), '')}';
  }

  Future<void> pickPhoto(ImageSource source) async {
    try {
      final pickedFile = await imagePicker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1200,
        maxHeight: 1200,
      );

      if (pickedFile == null) return;

      isUploadingPhoto.value = true;

      final response = await apiService.uploadFile(
        '${ApiConfig.baseUrl}/mobile/profile/photo',
        filePath: pickedFile.path,
        fieldName: 'foto_profil',
      );

      final data = response['user'];

      if (data is Map<String, dynamic>) {
        _setUser(UserModel.fromJson(data));
      } else {
        await loadProfile();
      }

      AppSnackbar.success(
        'Foto Diperbarui',
        'Foto profil Anda berhasil diperbarui.',
      );
    } catch (e) {
      AppSnackbar.showError(
        e,
        title: 'Gagal Mengunggah Foto',
        defaultMessage: 'Gagal mengunggah foto profil. Silakan pilih foto lain atau coba lagi.',
      );
    } finally {
      isUploadingPhoto.value = false;
    }
  }

  void showPhotoOptions() {
    Get.bottomSheet(
      SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE4E1E9),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 20),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Ubah foto profil',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF29243A),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.camera_alt_outlined,
                  color: Color(0xFF8833E6),
                ),
                title: const Text('Ambil dari kamera'),
                onTap: () {
                  Get.back();
                  pickPhoto(ImageSource.camera);
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.photo_library_outlined,
                  color: Color(0xFF8833E6),
                ),
                title: const Text('Pilih dari galeri'),
                onTap: () {
                  Get.back();
                  pickPhoto(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  Future<void> saveProfile() async {
    if (nameController.text.trim().isEmpty) {
      AppSnackbar.warning('Perhatian', 'Nama lengkap tidak boleh kosong.');
      return;
    }

    try {
      isSaving.value = true;

      final response = await apiService.putAuthenticated(
        '${ApiConfig.baseUrl}/mobile/profile',
        data: {
          'name': nameController.text.trim(),
          'whatsapp': whatsappController.text.trim(),
          'domisili': domisiliController.text.trim(),
        },
      );

      final data = response['user'];

      if (data is Map<String, dynamic>) {
        _setUser(UserModel.fromJson(data));
      } else {
        await loadProfile();
      }

      AppSnackbar.success(
        'Berhasil',
        response['message']?.toString() ??
            'Informasi pribadi Anda berhasil diperbarui.',
      );
    } catch (e) {
      AppSnackbar.showError(
        e,
        title: 'Gagal Menyimpan',
        defaultMessage: 'Gagal memperbarui informasi profil Anda.',
      );
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> changePassword() async {
    final current = currentPasswordController.text;
    final password = newPasswordController.text;
    final confirmation = confirmPasswordController.text;

    if (current.isEmpty || password.isEmpty || confirmation.isEmpty) {
      AppSnackbar.warning('Perhatian', 'Semua kolom kata sandi wajib diisi.');
      return;
    }

    if (password.length < 8) {
      AppSnackbar.warning(
        'Perhatian',
        'Kata sandi baru minimal harus terdiri dari 8 karakter.',
      );
      return;
    }

    if (password != confirmation) {
      AppSnackbar.warning('Perhatian', 'Konfirmasi kata sandi tidak cocok.');
      return;
    }

    try {
      isChangingPassword.value = true;

      final response = await apiService.putAuthenticated(
        '${ApiConfig.baseUrl}/mobile/change-password',
        data: {
          'current_password': current,
          'password': password,
          'password_confirmation': confirmation,
        },
      );

      currentPasswordController.clear();
      newPasswordController.clear();
      confirmPasswordController.clear();

      AppSnackbar.success(
        'Berhasil',
        response['message']?.toString() ?? 'Kata sandi berhasil diperbarui.',
      );
    } catch (e) {
      AppSnackbar.showError(
        e,
        title: 'Gagal Mengubah Kata Sandi',
        defaultMessage:
            'Gagal memperbarui kata sandi. Pastikan kata sandi lama Anda benar.',
      );
    } finally {
      isChangingPassword.value = false;
    }
  }
}
