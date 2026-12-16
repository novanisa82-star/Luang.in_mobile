import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:luang_in/modules/profile/controllers/profile_controller.dart';
import 'package:luang_in/utils/pallete_color.dart';

class VerifikasiKtpScreen extends StatelessWidget {
  const VerifikasiKtpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<ProfileController>()
        ? Get.find<ProfileController>()
        : Get.put(ProfileController());

    return Scaffold(
      backgroundColor: PalleteColor.pageBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: PalleteColor.textDark,
          ),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'Verifikasi Identitas (KTP)',
          style: TextStyle(
            color: PalleteColor.textDark,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: Obx(() {
        final status = controller.statusVerifikasiKtp.value.toLowerCase();
        final alasan = controller.alasanPenolakanKtp.value;
        final isVerified = status == 'terverifikasi';

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStatusBanner(status, controller.nik.value, alasan),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3EFFA),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE4D4FF)),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.verified_user_outlined,
                      size: 20,
                      color: PalleteColor.primaryPurple,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Data KTP disimpan secara privat untuk memvalidasi identitas pelamar dan meningkatkan kepercayaan perusahaan.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF4C2B7A),
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (!isVerified) ...[
                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFECEAF2)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Nomor Induk Kependudukan (NIK)',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: PalleteColor.textDark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: controller.nikController,
                        keyboardType: TextInputType.number,
                        maxLength: 16,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: InputDecoration(
                          counterText: '',
                          hintText: 'Masukkan 16 digit NIK sesuai KTP',
                          hintStyle: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF9994A5),
                          ),
                          prefixIcon: const Icon(
                            Icons.credit_card_rounded,
                            color: PalleteColor.primaryPurple,
                            size: 20,
                          ),
                          filled: true,
                          fillColor: const Color(0xFFFAF9FC),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: Color(0xFFE8E4F0),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: PalleteColor.primaryPurple,
                              width: 1.4,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Foto KTP',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: PalleteColor.textDark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildPhotoPicker(context, controller),
                      const SizedBox(height: 22),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: controller.isUploadingKtp.value
                              ? null
                              : () async {
                                  await controller.submitKtpVerification();
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: PalleteColor.primaryPurple,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: controller.isUploadingKtp.value
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  status == 'menunggu'
                                      ? 'Perbarui Dokumen KTP'
                                      : 'Kirim Verifikasi KTP',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      }),
    );
  }

  Widget _buildStatusBanner(String status, String nik, String alasan) {
    final Color color;
    final Color bg;
    final IconData icon;
    final String title;
    final String desc;

    switch (status) {
      case 'terverifikasi':
        color = PalleteColor.successColor;
        bg = PalleteColor.successBackground;
        icon = Icons.verified_rounded;
        title = 'Identitas Terverifikasi';
        desc = nik.isNotEmpty
            ? 'NIK $nik telah diverifikasi dan aktif.'
            : 'KTP Anda telah terverifikasi.';
        break;
      case 'menunggu':
        color = const Color(0xFFB45309);
        bg = const Color(0xFFFEF3C7);
        icon = Icons.hourglass_top_rounded;
        title = 'Menunggu Verifikasi';
        desc = 'Dokumen KTP Anda sedang dalam antrean peninjauan admin.';
        break;
      case 'ditolak':
        color = const Color(0xFFDC2626);
        bg = const Color(0xFFFEE2E2);
        icon = Icons.error_outline_rounded;
        title = 'Verifikasi Ditolak';
        desc = alasan.isNotEmpty
            ? 'Alasan: $alasan. Silakan unggah ulang foto KTP yang jelas.'
            : 'Dokumen belum sesuai. Silakan unggah ulang foto KTP yang jelas.';
        break;
      default:
        color = const Color(0xFF6B7280);
        bg = const Color(0xFFF3F4F6);
        icon = Icons.badge_outlined;
        title = 'Belum Diverifikasi';
        desc = 'Lengkapi NIK dan foto KTP Anda untuk verifikasi akun.';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withOpacity(0.22)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.75),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  desc,
                  style: TextStyle(
                    fontSize: 12,
                    color: color.withOpacity(0.9),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoPicker(BuildContext context, ProfileController controller) {
    final path = controller.selectedKtpPath.value;

    return GestureDetector(
      onTap: () => _showPickerOptions(context, controller),
      child: Container(
        width: double.infinity,
        height: 175,
        decoration: BoxDecoration(
          color: const Color(0xFFFAF9FC),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: path != null
                ? PalleteColor.primaryPurple
                : const Color(0xFFDCD6EA),
            width: path != null ? 1.4 : 1,
          ),
        ),
        child: path != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (!kIsWeb)
                      Image.file(File(path), fit: BoxFit.cover)
                    else
                      const Center(
                        child: Icon(
                          Icons.image_rounded,
                          size: 42,
                          color: PalleteColor.primaryPurple,
                        ),
                      ),
                    Positioned(
                      right: 10,
                      bottom: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.65),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.edit_rounded,
                              size: 13,
                              color: Colors.white,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Ganti Foto',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              )
            : const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_a_photo_outlined,
                    size: 34,
                    color: PalleteColor.primaryPurple,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Pilih atau Ambil Foto KTP',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: PalleteColor.textDark,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Pastikan foto KTP jelas, tidak buram, maks. 5 MB',
                    style: TextStyle(fontSize: 11, color: Color(0xFF9994A5)),
                  ),
                ],
              ),
      ),
    );
  }

  void _showPickerOptions(BuildContext context, ProfileController controller) {
    Get.bottomSheet(
      SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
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
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(
                  Icons.camera_alt_outlined,
                  color: PalleteColor.primaryPurple,
                ),
                title: const Text('Ambil Foto dari Kamera'),
                onTap: () {
                  Get.back();
                  controller.pickKtpImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.photo_library_outlined,
                  color: PalleteColor.primaryPurple,
                ),
                title: const Text('Pilih dari Galeri'),
                onTap: () {
                  Get.back();
                  controller.pickKtpImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
