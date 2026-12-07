import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:luang_in/utils/pallete_color.dart';
import '../controllers/laporan_controller.dart';
import '../models/laporan_model.dart';

class LaporanScreen extends StatefulWidget {
  final int? pekerjaanId;
  final int? terlaporId;
  final String? namaPekerjaan;
  final String? namaPerusahaan;
  final int initialTab;

  const LaporanScreen({
    super.key,
    this.pekerjaanId,
    this.terlaporId,
    this.namaPekerjaan,
    this.namaPerusahaan,
    this.initialTab = 0,
  });

  @override
  State<LaporanScreen> createState() => _LaporanScreenState();
}

class _LaporanScreenState extends State<LaporanScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late LaporanController controller;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab,
    );
    controller = Get.put(LaporanController());
    controller.setTargetPekerjaan(
      jobId: widget.pekerjaanId,
      ptId: widget.terlaporId,
      posisi: widget.namaPekerjaan,
      perusahaan: widget.namaPerusahaan,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
          'Pengaduan & Bantuan',
          style: TextStyle(
            color: PalleteColor.textDark,
            fontWeight: FontWeight.w800,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          labelColor: PalleteColor.primaryPurple,
          unselectedLabelColor: PalleteColor.textGrey,
          indicatorColor: PalleteColor.primaryPurple,
          indicatorWeight: 2.5,
          labelStyle: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 13,
          ),
          tabs: const [
            Tab(text: 'Buat Pengaduan'),
            Tab(text: 'Riwayat Laporan'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildFormTab(), _buildHistoryTab()],
      ),
    );
  }

  Widget _buildFormTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.namaPekerjaan != null &&
              widget.namaPekerjaan!.isNotEmpty) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: PalleteColor.lightPurple,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: PalleteColor.primaryPurple.withOpacity(0.25),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.work_outline_rounded,
                    color: PalleteColor.primaryPurple,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.namaPekerjaan!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: PalleteColor.textDark,
                          ),
                        ),
                        if (widget.namaPerusahaan != null)
                          Text(
                            widget.namaPerusahaan!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              color: PalleteColor.textGrey,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: PalleteColor.borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Kategori Pengaduan *',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: PalleteColor.textDark,
                  ),
                ),
                const SizedBox(height: 8),
                Obx(
                  () => Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: controller.kategoriOptions.map((opt) {
                      final selected =
                          controller.selectedKategori.value == opt['value'];
                      return ChoiceChip(
                        label: Text(
                          opt['label']!,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: selected
                                ? Colors.white
                                : PalleteColor.textDark,
                          ),
                        ),
                        selected: selected,
                        selectedColor: PalleteColor.primaryPurple,
                        backgroundColor: PalleteColor.inputBackground,
                        onSelected: (_) {
                          controller.selectedKategori.value = opt['value']!;
                        },
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Judul Pengaduan *',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: PalleteColor.textDark,
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: controller.judulController,
                  style: const TextStyle(fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'Contoh: Upah yang dibayarkan tidak sesuai',
                    hintStyle: const TextStyle(
                      fontSize: 12,
                      color: PalleteColor.textGrey,
                    ),
                    filled: true,
                    fillColor: PalleteColor.inputBackground,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: PalleteColor.borderColor),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: PalleteColor.borderColor),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Kronologi & Detail Masalah *',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: PalleteColor.textDark,
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: controller.deskripsiController,
                  maxLines: 4,
                  style: const TextStyle(fontSize: 13),
                  decoration: InputDecoration(
                    hintText:
                        'Ceritakan kejadian secara jelas agar tim Superadmin dapat menindaklanjuti...',
                    hintStyle: const TextStyle(
                      fontSize: 12,
                      color: PalleteColor.textGrey,
                    ),
                    filled: true,
                    fillColor: PalleteColor.inputBackground,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: PalleteColor.borderColor),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: PalleteColor.borderColor),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Bukti Pendukung (Opsional - Foto/PDF)',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: PalleteColor.textDark,
                  ),
                ),
                const SizedBox(height: 8),
                Obx(() {
                  final path = controller.buktiPath.value;
                  final name = controller.buktiName.value;

                  if (path == null) {
                    return InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: controller.pickBukti,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 14,
                        ),
                        decoration: BoxDecoration(
                          color: PalleteColor.lightPurple.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: PalleteColor.primaryPurple.withOpacity(0.3),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.attach_file_rounded,
                              color: PalleteColor.primaryPurple,
                              size: 20,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Lampirkan Foto / Dokumen Bukti',
                              style: TextStyle(
                                color: PalleteColor.primaryPurple,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: PalleteColor.lightPurple,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.insert_drive_file_rounded,
                          color: PalleteColor.primaryPurple,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            name ?? 'File terpilih',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: PalleteColor.textDark,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: controller.clearBukti,
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 20),
                Obx(() {
                  final busy = controller.isSubmitting.value;
                  return SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: busy
                          ? null
                          : () async {
                              final ok = await controller.submitLaporan();
                              if (ok) {
                                _tabController.animateTo(1);
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: PalleteColor.primaryPurple,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: busy
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Kirim Pengaduan',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryTab() {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(
          child: CircularProgressIndicator(color: PalleteColor.primaryPurple),
        );
      }

      if (controller.laporanList.isEmpty) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  size: 48,
                  color: PalleteColor.primaryPurple,
                ),
                SizedBox(height: 12),
                Text(
                  'Belum Ada Pengaduan',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: PalleteColor.textDark,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Jika mengalami kendala dengan perusahaan atau lowongan, silakan buat pengaduan.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: PalleteColor.textGrey),
                ),
              ],
            ),
          ),
        );
      }

      return RefreshIndicator(
        color: PalleteColor.primaryPurple,
        onRefresh: controller.fetchLaporan,
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
          itemCount: controller.laporanList.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, idx) =>
              _buildLaporanCard(controller.laporanList[idx]),
        ),
      );
    });
  }

  Widget _buildLaporanCard(LaporanModel item) {
    Color statusBg;
    Color statusFg;
    switch (item.status.toLowerCase()) {
      case 'selesai':
        statusBg = const Color(0xFFDCFCE7);
        statusFg = const Color(0xFF15803D);
        break;
      case 'proses':
        statusBg = const Color(0xFFDBEAFE);
        statusFg = const Color(0xFF1D4ED8);
        break;
      case 'ditolak':
        statusBg = const Color(0xFFFFE4E6);
        statusFg = const Color(0xFFBE123C);
        break;
      default:
        statusBg = const Color(0xFFFEF3C7);
        statusFg = const Color(0xFFB45309);
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: PalleteColor.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.kategoriLabel,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: PalleteColor.primaryPurple,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  item.status.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: statusFg,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            item.judul,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: PalleteColor.textDark,
            ),
          ),
          if (item.namaPekerjaan != null) ...[
            const SizedBox(height: 3),
            Text(
              '${item.namaPekerjaan}${item.namaTerlapor != null ? ' · ${item.namaTerlapor}' : ''}',
              style: const TextStyle(
                fontSize: 11,
                color: PalleteColor.textGrey,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 6),
          Text(
            item.deskripsi,
            style: const TextStyle(
              fontSize: 12,
              color: PalleteColor.textGrey,
              height: 1.4,
            ),
          ),
          if (item.tindakanSuperadmin != null &&
              item.tindakanSuperadmin!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F0FF),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Tindakan Superadmin: ${item.tindakanSuperadmin!}',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: PalleteColor.primaryPurple,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
