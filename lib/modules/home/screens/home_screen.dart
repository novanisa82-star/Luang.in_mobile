import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../controllers/home_controller.dart';
import 'detail_screen.dart';
import '../../../utils/pallete_color.dart';
import '../controllers/location_controller.dart';
import 'package:luang_in/core/services/storage_service.dart';
import 'package:luang_in/modules/profile/screens/saved_jobs_screen.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({Key? key}) : super(key: key);

  final LocationController locationController = Get.put(
    LocationController(),
    permanent: true,
  );

  final HomeController controller = Get.put(HomeController(), permanent: true);

  Color get purple => PalleteColor.primaryPurple;

  static const Color pageColor = Color(0xFFFAF9FC);
  static const Color borderColor = Color(0xFFEAE7F0);
  static const Color mutedColor = Color(0xFF6E6A7C);
  static const Color darkColor = Color(0xFF181622);

  String _userGreetingName() {
    try {
      if (Get.isRegistered<StorageService>()) {
        final user = Get.find<StorageService>().getUser();
        final full = user?['name']?.toString().trim() ?? '';
        if (full.isNotEmpty) {
          return full.split(RegExp(r'\s+')).first;
        }
      }
    } catch (_) {}
    return 'Rekan';
  }

  String _rupiah(double value) {
    final digits = value.toInt().toString();
    final buffer = StringBuffer();

    for (int i = 0; i < digits.length; i++) {
      buffer.write(digits[i]);
      final remaining = digits.length - i - 1;

      if (remaining > 0 && remaining % 3 == 0) {
        buffer.write('.');
      }
    }

    return 'Rp$buffer';
  }

  String _formatDate(dynamic value) {
    if (value == null || value.toString().isEmpty) {
      return 'Tanggal tidak tersedia';
    }

    final date = DateTime.tryParse(value.toString());

    if (date == null) return 'Tanggal tidak tersedia';

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  void _showFilterBottomSheet(BuildContext context) {
    double minWage = controller.selectedMinWage.value.clamp(0.0, 10000000.0);
    String type = controller.selectedType.value;

    final jobTitleController = TextEditingController(
      text: controller.jobTitleFilterController.text,
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.42),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              child: Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.78,
                ),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 10),
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFDAD5E4),
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 14, 12),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF3EFFA),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.tune_rounded,
                              color: purple,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Filter Pekerjaan',
                                  style: TextStyle(
                                    color: darkColor,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Sesuaikan pencarian lowonganmu',
                                  style: TextStyle(
                                    color: mutedColor,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () {
                              setModalState(() {
                                minWage = 0;
                                type = 'Semua';
                                jobTitleController.clear();
                              });
                            },
                            style: TextButton.styleFrom(
                              foregroundColor: purple,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                            ),
                            icon: const Icon(
                              Icons.restart_alt_rounded,
                              size: 17,
                            ),
                            label: const Text(
                              'Reset',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: borderColor),
                    Flexible(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _filterHeading('Nama pekerjaan'),
                            const SizedBox(height: 8),
                            TextField(
                              controller: jobTitleController,
                              textInputAction: TextInputAction.search,
                              style: const TextStyle(
                                fontSize: 13.5,
                                color: darkColor,
                                fontWeight: FontWeight.w500,
                              ),
                              decoration: InputDecoration(
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                hintText: 'Contoh: Barista, kasir, admin...',
                                hintStyle: const TextStyle(
                                  fontSize: 13,
                                  color: mutedColor,
                                ),
                                prefixIcon: Icon(
                                  Icons.search_rounded,
                                  color: purple,
                                  size: 20,
                                ),
                                filled: true,
                                fillColor: pageColor,
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: const BorderSide(
                                    color: borderColor,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(
                                    color: purple,
                                    width: 1.4,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _filterHeading('Minimal upah'),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF3EFFA),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    minWage == 0
                                        ? 'Semua upah'
                                        : '${_rupiah(minWage)}+',
                                    style: TextStyle(
                                      color: purple,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
                              decoration: BoxDecoration(
                                color: pageColor,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: borderColor),
                              ),
                              child: Column(
                                children: [
                                  SliderTheme(
                                    data: SliderTheme.of(context).copyWith(
                                      trackHeight: 4,
                                      activeTrackColor: purple,
                                      inactiveTrackColor:
                                          const Color(0xFFE5DFEF),
                                      thumbColor: purple,
                                      overlayColor: purple.withOpacity(0.14),
                                      thumbShape: const RoundSliderThumbShape(
                                        enabledThumbRadius: 8,
                                      ),
                                    ),
                                    child: Slider(
                                      value: minWage,
                                      min: 0,
                                      max: 10000000,
                                      divisions: 40,
                                      onChanged: (value) {
                                        setModalState(() => minWage = value);
                                      },
                                    ),
                                  ),
                                  const Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Rp 0',
                                          style: TextStyle(
                                            color: mutedColor,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          'Rp 10 jt+',
                                          style: TextStyle(
                                            color: mutedColor,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            _filterHeading('Jenis pekerjaan'),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 9,
                              runSpacing: 8,
                              children: ['Semua', 'Daily', 'Shift'].map((
                                value,
                              ) {
                                return _choiceChip(
                                  label: value,
                                  selected: type == value,
                                  onTap: () {
                                    setModalState(() => type = value);
                                  },
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.fromLTRB(
                        20,
                        12,
                        20,
                        MediaQuery.of(context).viewInsets.bottom + 16,
                      ),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        border: Border(top: BorderSide(color: borderColor)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 46,
                              child: OutlinedButton(
                                onPressed: () {
                                  controller.resetFilter();
                                  Navigator.pop(sheetContext);
                                },
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: darkColor,
                                  side: const BorderSide(color: borderColor),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                child: const Text(
                                  'Reset',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: SizedBox(
                              height: 46,
                              child: ElevatedButton(
                                onPressed: () {
                                  controller.applyFilter(
                                    minWage: minWage,
                                    type: type,
                                    jobTitle: jobTitleController.text,
                                  );
                                  Navigator.pop(sheetContext);
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: purple,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                child: const Text(
                                  'Terapkan Filter',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      Future.delayed(const Duration(milliseconds: 400), () {
        jobTitleController.dispose();
      });
    });
  }

  Widget _filterHeading(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: darkColor,
        fontSize: 14,
        fontWeight: FontWeight.w800,
      ),
    );
  }

  Widget _choiceChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: selected ? const Color(0xFFF3EFFA) : Colors.white,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: selected ? purple.withOpacity(0.45) : borderColor,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? purple : const Color(0xFF777184),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  Widget _metaTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F3F8),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: mutedColor,
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: borderColor),
                        ),
                        child: Image.asset(
                          'assets/images/logo.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Halo, ${_userGreetingName()}!',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 18,
                                height: 1.2,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.4,
                                color: darkColor,
                              ),
                            ),
                            const SizedBox(height: 3),
                            GestureDetector(
                              onTap: () => locationController.getCurrentLocation(),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.location_on_outlined,
                                    color: purple,
                                    size: 14,
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Obx(
                                      () => Text(
                                        locationController.locationName.value,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: mutedColor,
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Material(
                        color: Colors.white,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => Get.to(
                            () => const SavedJobsScreen(),
                            transition: Transition.rightToLeft,
                          ),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: borderColor),
                            ),
                            child: const Icon(
                              Icons.bookmark_border_rounded,
                              size: 20,
                              color: darkColor,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
                .animate()
                .fadeIn(duration: 300.ms)
                .slideY(begin: -0.04, end: 0, duration: 300.ms),

            // Status Strip
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 2, 20, 12),
              child: GetBuilder<HomeController>(
                builder: (cnt) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: borderColor),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${cnt.filteredGigs.length} Lowongan Harian Tersedia',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: darkColor,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3FBF7),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0xFFD1FAE5)),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Siap Kerja Hari Ini',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF047857),
                                ),
                              ),
                              SizedBox(width: 5),
                              CircleAvatar(
                                radius: 3.5,
                                backgroundColor: Color(0xFF10B981),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 46,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: borderColor),
                      ),
                      child: TextField(
                        controller: controller.searchController,
                        onChanged: (_) => controller.update(),
                        decoration: const InputDecoration(
                          isDense: true,
                          hintText: 'Cari kerja harian, toko, atau keahlian...',
                          hintStyle: TextStyle(
                            color: Color(0xFF9C97AA),
                            fontSize: 12.5,
                          ),
                          prefixIcon: Icon(
                            Icons.search_rounded,
                            color: mutedColor,
                            size: 20,
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Obx(() {
                    final active = controller.isFilterActive.value;

                    return Material(
                      color: active ? purple : const Color(0xFF231D30),
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        onTap: () => _showFilterBottomSheet(context),
                        borderRadius: BorderRadius.circular(14),
                        child: const SizedBox(
                          height: 46,
                          width: 46,
                          child: Icon(
                            Icons.tune_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ).animate().fadeIn(delay: 80.ms),

            const SizedBox(height: 14),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Kategori pekerjaan',
                      style: TextStyle(
                        color: darkColor,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.swipe_rounded,
                    size: 15,
                    color: Colors.grey.shade400,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            SizedBox(
              height: 36,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: controller.categories.length,
                itemBuilder: (context, index) {
                  return Obx(() {
                    final selected = controller.selectedCategory.value == index;

                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Material(
                        color: selected
                            ? PalleteColor.lightPurple
                            : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        child: InkWell(
                          onTap: () => controller.changeCategory(index),
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            alignment: Alignment.center,
                            padding: const EdgeInsets.symmetric(horizontal: 15),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: selected
                                    ? purple.withOpacity(0.45)
                                    : borderColor,
                              ),
                            ),
                            child: Text(
                              controller.categories[index],
                              style: TextStyle(
                                color: selected ? purple : mutedColor,
                                fontSize: 12,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  });
                },
              ),
            ),

            const SizedBox(height: 16),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: GetBuilder<HomeController>(
                builder: (cnt) {
                  return Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Pekerjaan untukmu',
                          style: TextStyle(
                            color: darkColor,
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.4,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3EFFA),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${cnt.filteredGigs.length} lowongan',
                          style: TextStyle(
                            color: purple,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

            const SizedBox(height: 14),

            Expanded(
              child: GetBuilder<HomeController>(
                builder: (cnt) {
                  if (cnt.isLoading.value) {
                    return Center(
                      child: CircularProgressIndicator(color: purple),
                    );
                  }

                  if (cnt.errorMessage.value.isNotEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(26),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(18),
                              decoration: const BoxDecoration(
                                color: Color(0xFFF3EFFA),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.cloud_off_rounded,
                                color: purple,
                                size: 30,
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Belum bisa memuat lowongan',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: darkColor,
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              cnt.errorMessage.value,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: mutedColor,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 18),
                            ElevatedButton(
                              onPressed: cnt.fetchPekerjaan,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: purple,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Coba lagi'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final list = cnt.filteredGigs;

                  if (list.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 76,
                              height: 76,
                              decoration: const BoxDecoration(
                                color: Color(0xFFF3EFFA),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.search_off_rounded,
                                size: 34,
                                color: purple,
                              ),
                            ),
                            const SizedBox(height: 17),
                            const Text(
                              'Belum ada pekerjaan yang cocok',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: darkColor,
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 7),
                            const Text(
                              'Coba kata kunci atau ubah filter pencarianmu.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: mutedColor,
                                fontSize: 12,
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextButton(
                              onPressed: () {
                                controller.searchController.clear();
                                controller.resetFilter();
                                controller.changeCategory(0);
                                controller.update();
                              },
                              child: Text(
                                'Hapus semua filter',
                                style: TextStyle(
                                  color: purple,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return RefreshIndicator(
                    color: purple,
                    onRefresh: cnt.fetchPekerjaan,
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: const EdgeInsets.fromLTRB(20, 2, 20, 24),
                      itemCount: list.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 14),
                      itemBuilder: (context, index) {
                        final gig = list[index];
                        final jobId = gig['id'] as int?;
                        final duration = gig['duration']?.toString() ?? '';
                        final title = gig['title']?.toString() ?? '';
                        final company =
                            gig['nama_pt']?.toString() ?? 'Perusahaan';
                        final ptTerverifikasi = gig['pt_terverifikasi'] == true;
                        final price = gig['price']?.toString() ?? 'Rp0';
                        final type = gig['type']?.toString() ?? 'Daily';
                        final kuota = gig['kuota'] as int? ?? 1;
                        final totalDiterima =
                            gig['total_diterima'] as int? ?? 0;

                        return Material(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(18),
                                onTap: () {
                                  final selectedJob = cnt.pekerjaanList
                                      .firstWhereOrNull((p) => p.id == jobId);
                                  Get.to(
                                    () => DetailScreen(
                                      jobId: jobId,
                                      job: selectedJob,
                                    ),
                                    transition: Transition.rightToLeft,
                                    duration: const Duration(milliseconds: 280),
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(color: borderColor),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  title,
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    color: darkColor,
                                                    fontSize: 15.5,
                                                    height: 1.28,
                                                    fontWeight: FontWeight.w800,
                                                    letterSpacing: -0.25,
                                                  ),
                                                ),
                                                const SizedBox(height: 5),
                                                Obx(
                                                  () => Text(
                                                    '$company • ${cnt.getJobLocationLabel(jobId ?? 0, (gig['latitude'] as num?)?.toDouble() ?? 0.0, (gig['longitude'] as num?)?.toDouble() ?? 0.0)}',
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      color: mutedColor,
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          if (ptTerverifikasi) ...[
                                            const SizedBox(width: 8),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 4,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: PalleteColor.lightPurple,
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    Icons.verified_rounded,
                                                    size: 12,
                                                    color: purple,
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    'Mitra Terverifikasi',
                                                    style: TextStyle(
                                                      color: purple,
                                                      fontSize: 10,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),

                                      const SizedBox(height: 10),

                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 6,
                                        children: [
                                          _metaTag(type),
                                          if (duration.isNotEmpty)
                                            _metaTag(duration),
                                          _metaTag(
                                            totalDiterima > 0
                                                ? '$totalDiterima/$kuota diterima'
                                                : 'Butuh $kuota orang',
                                          ),
                                        ],
                                      ),

                                      const SizedBox(height: 14),
                                      const Divider(
                                        height: 1,
                                        color: Color(0xFFF0ECF5),
                                      ),
                                      const SizedBox(height: 12),

                                      Row(
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  price,
                                                  style: const TextStyle(
                                                    color: darkColor,
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.w800,
                                                    letterSpacing: -0.2,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  _formatDate(gig['time']),
                                                  style: const TextStyle(
                                                    color: mutedColor,
                                                    fontSize: 10.5,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 14,
                                              vertical: 9,
                                            ),
                                            decoration: BoxDecoration(
                                              color: purple,
                                              borderRadius:
                                                  BorderRadius.circular(11),
                                            ),
                                            child: const Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  'Lamar Cepat',
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 11.5,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                                SizedBox(width: 4),
                                                Icon(
                                                  Icons.bolt_rounded,
                                                  color: Colors.white,
                                                  size: 14,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            )
                            .animate(delay: Duration(milliseconds: 45 * index))
                            .fadeIn(duration: 300.ms)
                            .slideY(begin: 0.03, end: 0);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
