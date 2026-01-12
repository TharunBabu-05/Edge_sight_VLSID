import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiService extends ChangeNotifier {
  // Change this to your device IP address
  static const String baseUrl = 'http://192.168.1.100:5000';
  
  bool isRecording = false;
  String lastTranscript = '';
  String lastReply = '';
  int replySeq = 0;
  Timer? _pollingTimer;

  // Start recording audio
  Future<void> startRecording() async {
    isRecording = true;
    notifyListeners();
  }

  // Stop recording and upload audio
  Future<Map<String, dynamic>> stopRecording(String audioPath) async {
    isRecording = false;
    notifyListeners();
    
    try {
      var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/upload_audio'));
      request.files.add(await http.MultipartFile.fromPath('audio', audioPath));
      
      var response = await request.send();
      if (response.statusCode == 200) {
        // Audio uploaded successfully, get result
        final data = await getLatest();
        return {
          'text': data['transcript'] ?? '',
          'response': data['reply'] ?? '',
        };
      }
    } catch (e) {
      print('Error uploading audio: $e');
    }
    return {};
  }

  // Get latest conversation
  Future<Map<String, dynamic>> getLatest() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/get_latest'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        lastTranscript = data['transcript'] ?? '';
        lastReply = data['reply'] ?? '';
        replySeq = data['seq'] ?? 0;
        notifyListeners();
        return data;
      }
    } catch (e) {
      print('Error getting latest: $e');
    }
    return {};
  }

  // Start polling for updates
  void startPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      getLatest();
    });
  }

  // Stop polling
  void stopPolling() {
    _pollingTimer?.cancel();
  }

  // OCR Routes
  Future<void> ocrCapture() async {
    try {
      await http.get(Uri.parse('$baseUrl/ocr_capture'));
    } catch (e) {
      print('Error capturing OCR: $e');
    }
  }

  String getOcrImageUrl() {
    return '$baseUrl/ocr_result.jpg?${DateTime.now().millisecondsSinceEpoch}';
  }

  Future<String> getOcrText() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/ocr_text'));
      if (response.statusCode == 200) {
        return response.body;
      }
    } catch (e) {
      print('Error getting OCR text: $e');
    }
    return '';
  }

  // Object Detection Routes
  Future<void> detectCapture() async {
    try {
      await http.get(Uri.parse('$baseUrl/detect_capture'));
    } catch (e) {
      print('Error capturing detection: $e');
    }
  }

  String getDetectImageUrl() {
    return '$baseUrl/detect_result.jpg?${DateTime.now().millisecondsSinceEpoch}';
  }

  Future<String> getDetectText() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/det_text'));
      if (response.statusCode == 200) {
        return response.body;
      }
    } catch (e) {
      print('Error getting detection text: $e');
    }
    return '';
  }

  @override
  void dispose() {
    stopPolling();
    super.dispose();
  }
}
