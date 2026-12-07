import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:luang_in/core/config/api_config.dart';
import 'package:luang_in/core/services/api_service.dart';
import 'package:luang_in/utils/app_snackbar.dart';
import '../models/laporan_model.dart';

class LaporanController extends GetxController {
  final ApiService apiService = Get.find<ApiService>();

  final RxList<LaporanModel> laporanList = <LaporanModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isSubmitting = false.obs;

  final RxString selectedKategori = 'upah_tidak_sesuai'.obs;
  final judulController = TextEditingController();
  final deskripsiController = TextEditingController();

  final RxnString buktiPath = RxnString();
  final RxnString buktiName = RxnString();

  int? pekerjaanId;
  int? terlaporId;
  String? namaPekerjaan;
  String? namaPerusahaan;

  final List<Map<String, String>> kategoriOptions = [
    {'value': 'upah_tidak_sesuai', 'label': 'Upah Tidak Sesuai Kesepakatan'},
    {'value': 'pelanggaran_sop', 'label': 'Pelanggaran SOP / Perilaku'},
    {'value': 'penipuan_loker', 'label': 'Dugaan Penipuan Loker'},
    {'value': 'kontak_palsu', 'label': 'Kontak / Identitas Palsu'},
    {'value': 'lainnya', 'label': 'Laporan Lainnya'},
  ];

  void setTargetPekerjaan({
    int? jobId,
    int? ptId,
    String? posisi,
    String? perusahaan,
  }) {
    pekerjaanId = jobId;
    terlaporId = ptId;
    namaPekerjaan = posisi;
    namaPerusahaan = perusahaan;
  }

  @override
  void onInit() {
    super.onInit();
    fetchLaporan();
  }

  @override
  void onClose() {
    judulController.dispose();
    deskripsiController.dispose();
    super.onClose();
  }

  Future<void> fetchLaporan() async {
    try {
      isLoading.value = true;
      final res = await apiService.getAuthenticated(ApiConfig.laporan);
      final data = res['data'];
      if (data is List) {
        laporanList.assignAll(
          data.whereType<Map<String, dynamic>>().map(LaporanModel.fromJson),
        );
      }
    } catch (e) {
      debugPrint('⚠️ [LAPORAN] Gagal memuat laporan: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> pickBukti() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
      );
      if (files.isNotEmpty) {
        final file = files.first;
        if (file.path != null) {
          buktiPath.value = file.path;
          buktiName.value = file.name;
        }
      }
    } catch (e) {
      AppSnackbar.error('Gagal Memilih File', 'Tidak dapat memilih bukti: $e');
    }
  }

  void clearBukti() {
    buktiPath.value = null;
    buktiName.value = null;
  }

  Future<bool> submitLaporan() async {
    final judul = judulController.text.trim();
    final deskripsi = deskripsiController.text.trim();

    if (judul.isEmpty) {
      AppSnackbar.warning('Perhatian', 'Judul pengaduan wajib diisi.');
      return false;
    }
    if (deskripsi.isEmpty) {
      AppSnackbar.warning('Perhatian', 'Kronologi masalah wajib diisi.');
      return false;
    }

    try {
      isSubmitting.value = true;
      final fields = <String, String>{
        'kategori': selectedKategori.value,
        'judul': judul,
        'deskripsi': deskripsi,
        if (pekerjaanId != null) 'pekerjaan_id': pekerjaanId.toString(),
        if (terlaporId != null) 'terlapor_id': terlaporId.toString(),
      };

      final res = await apiService.postMultipartAuthenticated(
        ApiConfig.laporan,
        fields: fields,
        filePath: buktiPath.value,
        fileFieldName: 'bukti',
      );

      judulController.clear();
      deskripsiController.clear();
      clearBukti();

      AppSnackbar.success(
        'Pengaduan Terkirim',
        res['message']?.toString() ??
            'Pengaduan Anda telah diterima dan akan ditinjau Superadmin.',
      );

      await fetchLaporan();
      return true;
    } catch (e) {
      AppSnackbar.showError(
        e,
        title: 'Gagal Mengirim Pengaduan',
        defaultMessage: 'Tidak dapat mengirim pengaduan. Silakan coba lagi.',
      );
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }
}
