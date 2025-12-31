import 'package:flutter/material.dart';

class AppStateProvider extends ChangeNotifier {
  // Voice Assistant State
  bool _isListening = false;
  bool _isSpeaking = false;
  String _lastTranscript = '';
  String _lastReply = '';
  List<Map<String, dynamic>> _chatMessages = [];
  
  // Recording States
  bool _isDiaryRecording = false;
  bool _isMedicalRecording = false;
  bool _isMentalVoiceRecording = false;
  
  // Current Module (for analytics)
  String? _currentModule;
  DateTime? _moduleStartTime;
  
  // Getters
  bool get isListening => _isListening;
  bool get isSpeaking => _isSpeaking;
  String get lastTranscript => _lastTranscript;
  String get lastReply => _lastReply;
  List<Map<String, dynamic>> get chatMessages => _chatMessages;
  bool get isDiaryRecording => _isDiaryRecording;
  bool get isMedicalRecording => _isMedicalRecording;
  bool get isMentalVoiceRecording => _isMentalVoiceRecording;
  String? get currentModule => _currentModule;
  DateTime? get moduleStartTime => _moduleStartTime;
  
  // Setters and Actions
  void setListening(bool value) {
    _isListening = value;
    notifyListeners();
  }
  
  void setSpeaking(bool value) {
    _isSpeaking = value;
    notifyListeners();
  }
  
  void setLastTranscript(String value) {
    _lastTranscript = value;
    notifyListeners();
  }
  
  void setLastReply(String value) {
    _lastReply = value;
    notifyListeners();
  }
  
  void addChatMessage(Map<String, dynamic> message) {
    _chatMessages.add(message);
    notifyListeners();
  }
  
  void clearChat() {
    _chatMessages.clear();
    _lastTranscript = '';
    _lastReply = '';
    notifyListeners();
  }
  
  void setDiaryRecording(bool value) {
    _isDiaryRecording = value;
    notifyListeners();
  }
  
  void setMedicalRecording(bool value) {
    _isMedicalRecording = value;
    notifyListeners();
  }
  
  void setMentalVoiceRecording(bool value) {
    _isMentalVoiceRecording = value;
    notifyListeners();
  }
  
  void startModule(String moduleName) {
    _currentModule = moduleName;
    _moduleStartTime = DateTime.now();
    notifyListeners();
  }
  
  void endModule() {
    _currentModule = null;
    _moduleStartTime = null;
    notifyListeners();
  }
}
