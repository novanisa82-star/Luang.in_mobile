import 'dart:convert';
import 'dart:io';
import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:xml/xml.dart';

class DocumentHelper {
  /// Memeriksa apakah ekstensi berkas adalah gambar
  static bool isImageFile(String path) {
    final ext = path.split('.').last.toLowerCase();
    return ['jpg', 'jpeg', 'png', 'webp', 'heic', 'bmp'].contains(ext);
  }

  /// Memeriksa apakah ekstensi berkas adalah PDF
  static bool isPdfFile(String path) {
    return path.toLowerCase().endsWith('.pdf');
  }

  /// Format ukuran berkas (bytes -> KB/MB)
  static String formatFileSize(int bytes) {
    if (bytes <= 0) return '0 B';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  /// Ekstraksi teks dari berkas CV (PDF atau teks biasa)
  static Future<String> extractTextFromFile(File file) async {
    final path = file.path.toLowerCase();

    if (path.endsWith('.txt') ||
        path.endsWith('.csv') ||
        path.endsWith('.md') ||
        path.endsWith('.rtf')) {
      try {
        return await file.readAsString();
      } catch (_) {
        final bytes = await file.readAsBytes();
        return latin1.decode(bytes);
      }
    }

    if (path.endsWith('.pdf')) {
      return await _extractTextFromPdf(file);
    }

    if (path.endsWith('.docx')) {
      return await _extractTextFromDocx(file);
    }

    // Default fallback untuk file teks lainnya
    try {
      final bytes = await file.readAsBytes();
      final sample = utf8.decode(bytes, allowMalformed: true);
      if (sample.trim().isNotEmpty) {
        return sample;
      }
    } catch (_) {}

    return 'Format dokumen ini memerlukan pembaca khusus.';
  }

  /// Ekstraksi teks menggunakan Syncfusion PDF TextExtractor resmi
  static Future<String> _extractTextFromPdf(File file) async {
    try {
      final bytes = await file.readAsBytes();
      final PdfDocument document = PdfDocument(inputBytes: bytes);
      final String extractedText = PdfTextExtractor(document).extractText();
      document.dispose();

      final cleanText = extractedText.trim();
      if (cleanText.isNotEmpty) {
        debugPrint(
          '✅ [PDF EXTRACT SUCCESS] Berhasil mengekstrak ${cleanText.length} karakter teks.',
        );
        return cleanText;
      }

      return 'Dokumen PDF terbaca, namun tidak ditemukan teks (kemungkinan berupa pindaian/scan foto). Disarankan mengunggah foto langsung atau dokumen teks.';
    } catch (e) {
      debugPrint('⚠️ [PDF EXTRACT ERROR] $e');
      return 'Gagal mengekstrak isi dokumen PDF: $e';
    }
  }

  /// Ekstraksi teks dari berkas Word (.docx) via ZIP + XML parser
  static Future<String> _extractTextFromDocx(File file) async {
    try {
      final bytes = await file.readAsBytes();
      final archive = ZipDecoder().decodeBytes(bytes);
      final docEntry = archive.findFile('word/document.xml');

      if (docEntry == null) {
        return 'Isi dokumen Word (.docx) tidak ditemukan.';
      }

      final xmlContent = utf8.decode(docEntry.content as List<int>);
      final xmlDoc = XmlDocument.parse(xmlContent);
      final buffer = StringBuffer();

      for (final paragraph in xmlDoc.findAllElements('w:p')) {
        final line = paragraph
            .findAllElements('w:t')
            .map((node) => node.innerText)
            .join();
        if (line.trim().isNotEmpty) {
          buffer.writeln(line.trim());
        }
      }

      final cleanText = buffer.toString().trim();
      if (cleanText.isNotEmpty) {
        debugPrint(
          '✅ [DOCX EXTRACT SUCCESS] Berhasil mengekstrak ${cleanText.length} karakter teks.',
        );
        return cleanText;
      }

      return 'Dokumen Word terbaca, namun tidak ditemukan teks di dalamnya.';
    } catch (e) {
      debugPrint('⚠️ [DOCX EXTRACT ERROR] $e');
      return 'Gagal mengekstrak isi dokumen Word (.docx): $e';
    }
  }

  /// Ekstraksi teks dari foto/gambar CV (JPG/PNG) menggunakan ML Kit OCR
  static Future<String> extractTextFromImage(File file) async {
    final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final inputImage = InputImage.fromFile(file);
      final recognizedText = await textRecognizer.processImage(inputImage);
      final cleanText = recognizedText.text.trim();
      if (cleanText.isNotEmpty) {
        debugPrint(
          '✅ [IMAGE OCR SUCCESS] Berhasil membaca ${cleanText.length} karakter dari gambar.',
        );
      }
      return cleanText;
    } catch (e) {
      debugPrint('⚠️ [IMAGE OCR ERROR] $e');
      return '';
    } finally {
      await textRecognizer.close();
    }
  }
}
