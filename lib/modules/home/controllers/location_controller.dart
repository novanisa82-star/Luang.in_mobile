import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class LocationController extends GetxController {
  final locationName = 'Mendeteksi lokasi...'.obs;
  final currentPosition = Rxn<Position>();
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    getCurrentLocation();
  }

  Future<void> getCurrentLocation() async {
    try {
      isLoading.value = true;
      locationName.value = 'Mendeteksi lokasi...';

      final serviceEnabled =
          await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        locationName.value = 'Aktifkan layanan lokasi';
        return;
      }

      var permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        locationName.value = 'Izin lokasi belum diberikan';
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      currentPosition.value = position;

      if (kIsWeb) {
        locationName.value =
            '${position.latitude.toStringAsFixed(4)}, '
            '${position.longitude.toStringAsFixed(4)}';
        return;
      }

      final places = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (places.isNotEmpty) {
        locationName.value = _formatPlacemark(places.first);
      } else {
        locationName.value = 'Lokasi ditemukan';
      }
    } catch (e) {
      locationName.value = 'Lokasi tidak tersedia';
      debugPrint('Error lokasi: $e');
    } finally {
      isLoading.value = false;
    }
  }

  String _formatPlacemark(Placemark place) {
    final subLoc = place.subLocality?.trim() ?? '';
    final loc = place.locality?.trim() ?? '';
    final subAdmin = place.subAdministrativeArea?.trim() ?? '';
    final admin = place.administrativeArea?.trim() ?? '';

    final parts = <String>[];
    if (subLoc.isNotEmpty) parts.add(subLoc);
    if (loc.isNotEmpty && loc.toLowerCase() != subLoc.toLowerCase()) {
      parts.add(loc);
    }
    if (parts.isEmpty && subAdmin.isNotEmpty) parts.add(subAdmin);
    if (parts.isEmpty && admin.isNotEmpty) parts.add(admin);

    return parts.isNotEmpty ? parts.join(', ') : 'Lokasi ditemukan';
  }
}
