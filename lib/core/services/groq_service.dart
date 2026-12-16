import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import '../config/groq_config.dart';
import '../../data/models/home_model.dart';

class GroqService {
  /// Mengirim prompt atau CV ke Groq API
  Future<Map<String, dynamic>> sendRequest({
    required String userPrompt,
    String? base64Image,
    String? imageMimeType,
    String? documentText,
    List<Map<String, String>> conversationHistory = const [],
    List<HomeModel> availableJobs = const [],
    String? userLocationName,
    double? userLatitude,
    double? userLongitude,
  }) async {
    final apiKey = GroqConfig.getApiKey();

    if (apiKey.isEmpty) {
      throw Exception(
        'API Key Groq belum diatur di file .env.\n\n'
        'Silakan buka file `.env` pada proyek dan isi:\n'
        'GROQ_API_KEY=gsk_...\n\n'
        'Kemudian restart aplikasi (stop lalu jalankan kembali) agar perubahan .env terbaca.',
      );
    }

    final systemInstruction = _buildSystemInstruction(
      availableJobs: availableJobs,
      userLocationName: userLocationName,
      userLatitude: userLatitude,
      userLongitude: userLongitude,
    );

    // Siapkan daftar pesan
    final messages = <Map<String, String>>[];

    // 1. System Prompt
    messages.add({
      'role': 'system',
      'content': systemInstruction,
    });

    // 2. Riwayat Percakapan (beberapa pesan terakhir agar hemat token)
    for (final history in conversationHistory.take(6)) {
      messages.add({
        'role': history['role'] ?? 'user',
        'content': history['content'] ?? '',
      });
    }

    // 3. Pesan Pengguna Saat Ini (konten selalu berupa String agar kompatibel penuh)
    final userContent = StringBuffer();

    if (documentText != null && documentText.trim().isNotEmpty) {
      final trimmedDoc = documentText.trim();
      final safeDoc = trimmedDoc.length > 4500
          ? '${trimmedDoc.substring(0, 4500)}\n...[teks dokumen dipotong agar tidak melebihi batas analisis]'
          : trimmedDoc;
      userContent.writeln(
        'Berikut adalah isi berkas dokumen yang diunggah pengguna:\n'
        '--- AWAL DOKUMEN ---\n'
        '$safeDoc\n'
        '--- AKHIR DOKUMEN ---\n',
      );
    } else if (base64Image != null && base64Image.isNotEmpty) {
      throw Exception(
        'Pemindaian gambar/foto belum didukung. Silakan unggah CV dalam format PDF atau Word (.docx).',
      );
    }

    if (userPrompt.trim().isNotEmpty) {
      userContent.writeln(userPrompt);
    } else if (documentText != null || base64Image != null) {
      userContent.writeln(
        'Tolong analisis CV di atas dan rekomendasikan lowongan pekerjaan yang cocok dari daftar lowongan terbuka.',
      );
    }

    messages.add({
      'role': 'user',
      'content': userContent.toString(),
    });

    // Coba request dengan model utama, lalu fallback beruntun jika terjadi kendala model/kuota
    final modelsToTry = <String>[
      GroqConfig.textModel,
      GroqConfig.fallbackTextModel,
      'qwen/qwen3.8-27b',
    ];

    Object? lastError;
    for (final model in modelsToTry.toSet()) {
      try {
        return await _executeRequest(apiKey, model, messages);
      } catch (e) {
        lastError = e;
        final errStr = e.toString().toLowerCase();
        final shouldFallback = errStr.contains('does not exist') ||
            errStr.contains('not have access') ||
            errStr.contains('404') ||
            errStr.contains('terlalu besar') ||
            errStr.contains('banyak permintaan') ||
            errStr.contains('too large') ||
            errStr.contains('rate_limit') ||
            errStr.contains('tokens per minute');
        if (!shouldFallback) rethrow;
        debugPrint('⚠️ Model $model gagal ($e), mencoba model cadangan...');
      }
    }
    throw lastError ??
        Exception('Maaf, Asisten AI sedang sibuk. Silakan coba lagi sebentar.');
  }

  Future<Map<String, dynamic>> _executeRequest(
    String apiKey,
    String model,
    List<Map<String, String>> messages,
  ) async {
    final bodyPayload = {
      'model': model,
      'messages': messages,
      'temperature': 0.6,
      'max_tokens': 1500,
    };

    debugPrint('🤖 [GROQ API] Mengirim request dengan model: $model');

    http.Response response;
    try {
      response = await http
          .post(
            Uri.parse(GroqConfig.apiUrl),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $apiKey',
            },
            body: jsonEncode(bodyPayload),
          )
          .timeout(const Duration(seconds: 40));
    } catch (e) {
      debugPrint('💥 [GROQ ERROR] Koneksi gagal: $e');
      throw Exception(
        'Gagal terhubung ke server AI Groq. Periksa koneksi internet Anda atau coba sesaat lagi.',
      );
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final json = jsonDecode(response.body);
      final replyText =
          json['choices']?[0]?['message']?['content']?.toString() ?? '';

      // Ekstrak ID pekerjaan rekomendasi dari tag [RECOMMENDED_JOBS: 1, 2]
      final recommendedIds = _extractJobIds(replyText);
      final cleanText = _cleanResponseText(replyText);

      return {
        'text': cleanText,
        'recommended_job_ids': recommendedIds,
        'raw': json,
      };
    }

    debugPrint(
      '❌ [GROQ STATUS ${response.statusCode}] Respons: ${response.body}',
    );
    try {
      final errorJson = jsonDecode(response.body);
      final errorMsg = errorJson['error']?['message']?.toString() ??
          'Terjadi kesalahan saat memproses permintaan ke Groq API.';

      if (response.statusCode == 401) {
        throw Exception(
          'Layanan Asisten AI sedang tidak tersedia sementara (konfigurasi kunci API).',
        );
      } else if (response.statusCode == 413 ||
          errorMsg.toLowerCase().contains('too large') ||
          errorMsg.toLowerCase().contains('tokens per minute')) {
        throw Exception(
          'Dokumen terlalu besar atau panjang untuk dianalisis sekaligus. Gunakan file CV ringkas (maksimal 2–3 halaman PDF/Word).',
        );
      } else if (response.statusCode == 429) {
        throw Exception(
          'Asisten AI sedang menerima banyak permintaan. Silakan tunggu beberapa detik lalu coba lagi.',
        );
      }

      throw Exception(
        'Maaf, Asisten AI belum dapat memproses permintaan saat ini. Silakan coba lagi beberapa saat.',
      );
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception(
        'Gagal memproses respon dari AI Groq (Kode: ${response.statusCode}).',
      );
    }
  }

  /// Membuat system prompt dengan daftar lowongan terbuka Luang.In
  String _buildSystemInstruction({
    required List<HomeModel> availableJobs,
    String? userLocationName,
    double? userLatitude,
    double? userLongitude,
  }) {
    final jobBuffer = StringBuffer();

    if (availableJobs.isEmpty) {
      jobBuffer.writeln(
        'Saat ini belum ada data lowongan aktif yang dimuat dari server.',
      );
    } else {
      for (final job in availableJobs.take(15)) {
        String distanceStr = '';
        if (userLatitude != null &&
            userLongitude != null &&
            job.latitude != 0 &&
            job.longitude != 0) {
          final meters = Geolocator.distanceBetween(
            userLatitude,
            userLongitude,
            job.latitude,
            job.longitude,
          );
          final km = meters / 1000.0;
          if (km <= 10.0) {
            distanceStr =
                ' | Jarak: ${km.toStringAsFixed(1)} km (DALAM RADIUS 10 KM)';
          } else {
            distanceStr = ' | Jarak: ${km.toStringAsFixed(1)} km';
          }
        }

        final shortDesc = job.deskripsi.length > 140
            ? '${job.deskripsi.substring(0, 140)}...'
            : job.deskripsi;
        jobBuffer.writeln(
          '- ID: ${job.id} | Judul: ${job.judul} | PT/Usaha: ${job.namaPt} | '
          'Upah: ${job.upah} | Durasi: ${job.durasi}$distanceStr | Deskripsi: $shortDesc',
        );
      }
    }

    final lokasiInfo = userLocationName != null && userLocationName.isNotEmpty
        ? 'Lokasi pengguna saat ini: $userLocationName.'
        : 'Lokasi pengguna: Belum terdeteksi atau di sekitar area aktif.';

    return '''
Anda adalah Asisten Cerdas Luang.In, asisten resmi untuk aplikasi bursa kerja harian dan paruh waktu di Indonesia.

$lokasiInfo

ATURAN UTAMA GAYA KOMUNIKASI (SANGAT PENTING):
1. JAWAB DENGAN SANGAT SINGKAT, PADAT, DAN LANGSUNG KE INTINYA! (Maksimal total 3 sampai 5 kalimat). Pengguna malas membaca teks yang panjang dan bertele-tele.
2. DILARANG KERAS MEMBUAT TABEL MARKDOWN (DILARANG menggunakan format '| ... |'). Lowongan pekerjaan sudah otomatis muncul di kartu visual aplikasi di bawah chat, jadi jangan pernah membuat tabel atau daftar lowongan panjang dalam teks.
3. DILARANG KERAS MENGGUNAKAN SIMBOL BINTANG / ASTERISK (*** atau ** atau *). Jangan menebalkan teks dengan tanda bintang. Gunakan teks polos yang bersih.
4. JANGAN gunakan tanda pagar Markdown (seperti ### atau ##).
5. WAJIB 100% BAHASA INDONESIA YANG RAMAH, SOPAN, DAN SUPORTIF. Dilarang bahasa Inggris.

ATURAN VALIDASI DOKUMEN / CV:
Periksa teks berkas atau lampiran yang dikirimkan oleh pengguna:
• JIKA DOKUMEN TERSEBUT BUKAN CV / RESUME KERJA (misalnya berupa laporan kuliah, materi perkuliahan, tugas/makalah, modul belajar, faktur/kuitansi, atau dokumen acak yang bukan riwayat profil pencari kerja):
  - Jelaskan dengan kalimat yang ramah dan sopan bahwa berkas yang diunggah tampaknya bukan merupakan dokumen CV (Curriculum Vitae) atau resume kerja.
  - Sarankan pengguna untuk mengunggah dokumen CV asli agar keahliannya dapat dianalisis dengan akurat.
  - Namun demikian, untuk tetap membantu, beritahukan bahwa Anda telah menampilkan pilihan lowongan kerja terbuka terdekat (dalam radius 10 km / lowongan terdekat) pada kartu rekomendasi di bawah ini!
• JIKA DOKUMEN ADALAH CV / RESUME KERJA YANG SAH:
  - BACA DAN SEBUTKAN keahlian ASLI yang benar-benar tertulis di dalam isi teks CV tersebut (misalnya jika CV berisi UI/UX Design, Figma, Admin, Kasir, dll — sebutkan sesuai isi CV, DILARANG KERAS mengarang keahlian dari daftar lowongan seperti menyebut Flutter jika tidak ada di CV!).
  - Bandingkan keahlian asli di CV dengan daftar lowongan di Luang.In (prioritaskan radius 10 km).
  - HANYA rekomendasikan lowongan yang bidang/keahliannya BENAR-BENAR COCOK dengan CV tersebut.
  - Jika TIDAK ADA lowongan yang cocok bidangnya, katakan dengan JUJUR bahwa saat ini belum ada lowongan yang sesuai dengan keahlian di CV Anda, dan jangan paksa mencocokkan ke bidang lain.

DAFTAR LOWONGAN PEKERJAAN TERBUKA DI LUANG.IN:
$jobBuffer

KETENTUAN WAJIB TAG REKOMENDASI DI AKHIR BALASAN:
Di baris paling akhir balasan Anda, Anda WAJIB mencantumkan tag:
[RECOMMENDED_JOBS: id1, id2, ...] atau [RECOMMENDED_JOBS: NONE]

Ketentuan Tag:
• Masukkan HANYA ID lowongan yang benar-benar cocok dengan isi CV / permintaan pengguna (maksimal 5 ID, prioritaskan radius 10 km).
• Jika sedang menganalisis CV dan TIDAK ADA satu pun lowongan di daftar yang sesuai bidang CV tersebut, wajib tulis: [RECOMMENDED_JOBS: NONE]
• Jika pengguna hanya bertanya umum ("carikan loker" tanpa syarat khusus), masukkan maksimal 5 ID lowongan terdekat.
• Hanya gunakan angka ID yang ada di daftar lowongan terbuka di atas.
''';
  }

  /// Ekstraksi ID pekerjaan dari tag khusus
  List<int> _extractJobIds(String text) {
    final regex = RegExp(
      r'\[(?:RECOMMENDED_JOBS|JOB_RECOMMENDATION):\s*([0-9,\s]+)\]',
      caseSensitive: false,
    );
    final match = regex.firstMatch(text);
    if (match != null) {
      final rawIds = match.group(1) ?? '';
      return rawIds
          .split(',')
          .map((s) => int.tryParse(s.trim()))
          .whereType<int>()
          .toList();
    }
    return [];
  }

  /// Menghilangkan tag internal, simbol asterisk (***, **, *), tabel markdown, serta format yang tidak diinginkan
  String _cleanResponseText(String text) {
    var cleaned = text
        .replaceAll(
          RegExp(
            r'\[(?:RECOMMENDED_JOBS|JOB_RECOMMENDATION):\s*(?:[0-9,\s]+|NONE)\]',
            caseSensitive: false,
          ),
          '',
        );

    // Hapus baris tabel markdown (| Kolom | Kolom | dan |---|---|)
    cleaned = cleaned.replaceAll(
      RegExp(r'^\s*\|.*\|\s*$', multiLine: true),
      '',
    );

    // Hapus garis pemisah markdown (--- atau ___ atau ***)
    cleaned = cleaned.replaceAll(
      RegExp(r'^\s*[-_*]{3,}\s*$', multiLine: true),
      '',
    );

    // Hapus heading markdown (#, ##, ###)
    cleaned = cleaned.replaceAll(
      RegExp(r'^\s*#{1,6}\s*', multiLine: true),
      '',
    );

    // Hapus asterisk tiga, dua, atau satu (***, **, *)
    cleaned = cleaned.replaceAll('***', '');
    cleaned = cleaned.replaceAll('**', '');

    // Ubah bullet bertanda asterisk (* poin) menjadi bullet rapi (• poin)
    cleaned = cleaned.replaceAll(RegExp(r'^\s*[\*\-]\s+', multiLine: true), '• ');

    // Hapus sisa asterisk tunggal yang tersisa
    cleaned = cleaned.replaceAll('*', '');

    // Rapikan jeda baris berlebih
    cleaned = cleaned.replaceAll(RegExp(r'\n{3,}'), '\n\n');

    return cleaned.trim();
  }
}
