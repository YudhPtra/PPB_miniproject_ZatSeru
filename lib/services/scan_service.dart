import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

// ================================================================
// Model hasil deteksi dari API
// ================================================================
class ScanResult {
  final List<String> detectedObjects;
  final List<ScannedCompound> compounds;

  ScanResult({required this.detectedObjects, required this.compounds});

  factory ScanResult.fromJson(Map<String, dynamic> json) {
    return ScanResult(
      detectedObjects: List<String>.from(json['detectedObjects'] ?? []),
      compounds: (json['compounds'] as List<dynamic>?)
              ?.map((c) => ScannedCompound.fromJson(c))
              .toList() ??
          [],
    );
  }
}

class ScannedCompound {
  final String id;
  final String name;
  final String formula;
  final String description;
  final String wujud;
  final String funFact;
  final String foundVia;   // objek yang memicu penemuan
  final String reason;     // penjelasan kenapa objek ini → senyawa ini
  final double confidence; // confidence score YOLO

  ScannedCompound({
    required this.id,
    required this.name,
    required this.formula,
    required this.description,
    required this.wujud,
    required this.funFact,
    required this.foundVia,
    required this.reason,
    required this.confidence,
  });

  factory ScannedCompound.fromJson(Map<String, dynamic> json) {
    return ScannedCompound(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      formula: json['formula'] ?? '',
      description: json['description'] ?? '',
      wujud: json['wujud'] ?? '',
      funFact: json['funFact'] ?? '',
      foundVia: json['foundVia'] ?? '',
      reason: json['reason'] ?? '',
      confidence: (json['confidence'] ?? 0.0).toDouble(),
    );
  }
}

// ================================================================
// Service
// ================================================================
class ScanService {
  // Ganti IP ini dengan IP laptop kamu saat development!
  // - Emulator Android → gunakan 10.0.2.2
  // - HP fisik         → gunakan IP laptop di jaringan WiFi yang sama
  //                      (cek dengan: ipconfig / ip a)
  static const String _baseUrl = 'http://192.168.1.5:5000';

  /// Kirim file gambar ke Flask API, terima hasil deteksi senyawa.
  Future<ScanResult?> scanImage(File imageFile) async {
    try {
      // Baca file dan encode ke base64
      final bytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(bytes);

      final response = await http
          .post(
            Uri.parse('$_baseUrl/scan'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'image': base64Image}),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return ScanResult.fromJson(json);
      } else {
        debugPrint('ScanService error: ${response.statusCode} ${response.body}');
        return null;
      }
    } catch (e) {
      debugPrint('ScanService exception: $e');
      return null;
    }
  }

  /// Cek apakah Flask API aktif
  Future<bool> isApiAlive() async {
    try {
      final response = await http
          .get(Uri.parse('$_baseUrl/health'))
          .timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}