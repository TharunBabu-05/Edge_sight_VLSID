import 'dart:convert';
import 'package:http/http.dart' as http;
import 'settings_service.dart';

class ApiService {
  // Board IP address - configurable via settings, default: 192.168.0.105:5000
  static String get baseUrl => SettingsService.getBackendUrl();
  
  // ============ VOICE ASSISTANT ============
  
  static Future<Map<String, dynamic>> startRecording() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/start'));
      return jsonDecode(response.body);
    } catch (e) {
      return {'error': e.toString()};
    }
  }
  
  static Future<Map<String, dynamic>> stopRecording() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/stop'));
      return jsonDecode(response.body);
    } catch (e) {
      return {'error': e.toString()};
    }
  }
  
  static Future<Map<String, dynamic>> getLatest() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/get_latest'));
      return jsonDecode(response.body);
    } catch (e) {
      return {'error': e.toString()};
    }
  }
  
  static Future<Map<String, dynamic>> getStatus() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/status'));
      return jsonDecode(response.body);
    } catch (e) {
      return {'error': e.toString()};
    }
  }
  
  // ============ DIARY ============
  
  static Future<Map<String, dynamic>> diaryStart() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/diary_start'));
      return jsonDecode(response.body);
    } catch (e) {
      return {'error': e.toString()};
    }
  }
  
  static Future<Map<String, dynamic>> diaryStop() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/diary_stop'));
      return jsonDecode(response.body);
    } catch (e) {
      return {'error': e.toString()};
    }
  }
  
  static Future<List<dynamic>> getDiaryList() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/diary_list'));
      return jsonDecode(response.body);
    } catch (e) {
      return [];
    }
  }
  
  static Future<String> getDiaryReadToday() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/diary_read_today'));
      return response.body;
    } catch (e) {
      return 'Error reading diary';
    }
  }
  
  static Future<String> getDiaryReadLast() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/diary_read_last'));
      return response.body;
    } catch (e) {
      return 'Error reading diary';
    }
  }
  
  // ============ MEDICAL ============
  
  static Future<Map<String, dynamic>> medicalStart() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/medical_start'));
      return jsonDecode(response.body);
    } catch (e) {
      return {'error': e.toString()};
    }
  }
  
  static Future<Map<String, dynamic>> medicalStop() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/medical_stop'));
      return jsonDecode(response.body);
    } catch (e) {
      return {'error': e.toString()};
    }
  }
  
  static Future<List<dynamic>> getMedicalList() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/medical_list'));
      return jsonDecode(response.body);
    } catch (e) {
      return [];
    }
  }
  
  static Future<String> getMedicalReadLast() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/medical_read_last'));
      return response.body;
    } catch (e) {
      return 'Error reading medical notes';
    }
  }
  
  // ============ MENTAL HEALTH ============
  
  static Future<Map<String, dynamic>> mentalVoiceStart() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/mental_voice_start'));
      return jsonDecode(response.body);
    } catch (e) {
      return {'error': e.toString()};
    }
  }
  
  static Future<Map<String, dynamic>> mentalVoiceStop() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/mental_voice_stop'));
      return jsonDecode(response.body);
    } catch (e) {
      return {'error': e.toString()};
    }
  }
  
  static Future<Map<String, dynamic>> mentalFaceStart() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/mental_face_start'));
      return jsonDecode(response.body);
    } catch (e) {
      return {'error': e.toString()};
    }
  }
  
  static Future<Map<String, dynamic>> mentalFaceAnalyze() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/mental_face_analyze'));
      return jsonDecode(response.body);
    } catch (e) {
      return {'error': e.toString()};
    }
  }
  
  static Future<List<dynamic>> getMentalHistory() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/mental_history'));
      return jsonDecode(response.body);
    } catch (e) {
      return [];
    }
  }
  
  static Future<Map<String, dynamic>> getMentalStats() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/mental_stats'));
      return jsonDecode(response.body);
    } catch (e) {
      return {'voice_emotions': [], 'face_emotions': []};
    }
  }
  
  static String getMentalFaceImageUrl() {
    return '$baseUrl/mental_face_image';
  }
  
  // ============ PARENTAL / ANALYTICS ============
  
  static Future<Map<String, dynamic>> getAnalyticsDailySummary() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/analytics/daily_summary'));
      return jsonDecode(response.body);
    } catch (e) {
      return {'total_seconds': 0, 'total_minutes': 0, 'module_breakdown': []};
    }
  }
  
  static Future<List<dynamic>> getAnalyticsModuleDetails() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/analytics/module_details'));
      return jsonDecode(response.body);
    } catch (e) {
      return [];
    }
  }
  
  static Future<Map<String, dynamic>> getAnalyticsMostUsed() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/analytics/most_used'));
      return jsonDecode(response.body);
    } catch (e) {
      return {'module': 'None', 'total_seconds': 0};
    }
  }
  
  // ============ OCR ============
  
  static Future<String> ocrCapture() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/ocr_capture'));
      return response.body;
    } catch (e) {
      return 'Error';
    }
  }
  
  static Future<String> getOcrText() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/ocr_text'));
      return response.body;
    } catch (e) {
      return '';
    }
  }
  
  static String getOcrResultImageUrl() {
    return '$baseUrl/ocr_result.jpg';
  }
  
  /// Get live camera feed URL for real-time preview
  static String getLiveCameraUrl() {
    return '$baseUrl/video_feed';
  }
  
  /// Get camera snapshot URL
  static String getCameraSnapshotUrl() {
    return '$baseUrl/camera_snapshot';
  }
  
  // ============ OBJECT DETECTION ============
  
  static Future<String> detectCapture() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/detect_capture'));
      return response.body;
    } catch (e) {
      return 'Error';
    }
  }
  
  static Future<String> getDetectText() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/det_text'));
      return response.body;
    } catch (e) {
      return '';
    }
  }
  
  static String getDetectResultImageUrl() {
    return '$baseUrl/detect_result.jpg';
  }
  
  // ============ LOCATION TRACKING ============
  
  static Future<Map<String, dynamic>> getLocationData() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/location_data'));
      return jsonDecode(response.body);
    } catch (e) {
      return {'error': e.toString()};
    }
  }
  
  static Future<Map<String, dynamic>> startNavRecording() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/start_nav_recording'));
      return jsonDecode(response.body);
    } catch (e) {
      return {'error': e.toString()};
    }
  }
  
  static Future<Map<String, dynamic>> stopNavRecording(double lat, double lng) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/stop_nav_recording'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'lat': lat, 'lng': lng}),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'error': e.toString()};
    }
  }
  
  static Future<Map<String, dynamic>> processNavigation(
    double lat,
    double lng,
    String destination,
  ) async {
    try {
      // First start recording on server
      await startNavRecording();
      
      // For Flutter, we use local speech recognition, so we'll directly call
      // a simplified navigation endpoint or use the destination text
      final response = await http.post(
        Uri.parse('$baseUrl/stop_nav_recording'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'lat': lat,
          'lng': lng,
          'destination': destination,
        }),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }
  
  static String getNavAudioUrl() {
    return '$baseUrl/nav_audio';
  }
  
  // ============ ANALYTICS LOGGING ============
  
  static Future<bool> logActivity(String module, String startTime, String endTime) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/log_activity'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'module': module,
          'start_time': startTime,
          'end_time': endTime,
        }),
      );
      final data = jsonDecode(response.body);
      return data['status'] == 'logged';
    } catch (e) {
      print('Error logging activity: $e');
      return false;
    }
  }
  
  // ============ MENTAL HEALTH LIST ============
  
  static Future<List<dynamic>> getMentalList() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/mental_list'));
      return jsonDecode(response.body);
    } catch (e) {
      return [];
    }
  }
  
  static Future<String> getMentalReadLast() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/mental_read_last'));
      return response.body;
    } catch (e) {
      return 'Error reading mental health checkups';
    }
  }
}
