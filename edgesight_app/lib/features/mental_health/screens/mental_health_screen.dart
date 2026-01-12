import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/speech_service.dart';
import '../../../core/services/gemini_service.dart';
import '../../../core/widgets/common_widgets.dart';

class MentalHealthScreen extends StatefulWidget {
  const MentalHealthScreen({super.key});

  @override
  State<MentalHealthScreen> createState() => _MentalHealthScreenState();
}

class _MentalHealthScreenState extends State<MentalHealthScreen> {
  bool _isVoiceRecording = false;
  bool _isLoading = false;
  bool _isFaceAnalyzing = false;
  List<dynamic> _history = [];
  String _currentTranscript = '';
  
  // Results
  String _detectedEmotion = '';
  double _confidence = 0.0;
  String _voiceText = '';
  String _tips = '';
  String _emotionType = '';
  String? _faceCaptureUrl;
  
  // Emotion chart data
  List<Map<String, dynamic>> _emotionChartData = [];
  
  // Activity logging
  DateTime? _moduleStartTime;

  final Map<String, String> _emotionEmojis = {
    'happy': '😊',
    'sad': '😢',
    'angry': '😠',
    'surprised': '😲',
    'fearful': '😨',
    'disgusted': '🤢',
    'neutral': '😐',
    'excited': '🤩',
    'anxious': '😰',
    'calm': '😌',
  };

  @override
  void initState() {
    super.initState();
    _moduleStartTime = DateTime.now();
    _loadHistory();
    _loadEmotionChartData();
    _greet();
  }

  @override
  void dispose() {
    _logActivity();
    super.dispose();
  }

  Future<void> _logActivity() async {
    if (_moduleStartTime != null) {
      final startStr = _moduleStartTime!.toIso8601String();
      final endStr = DateTime.now().toIso8601String();
      await ApiService.logActivity('mental', startStr, endStr);
    }
  }

  void _greet() {
    Future.delayed(const Duration(milliseconds: 500), () {
      SpeechService.speak(
        'Mental Health Checkup opened. You can check your emotional state through voice analysis '
        'or facial expression analysis. Tap the corresponding button to begin.',
      );
    });
  }

  Future<void> _loadHistory() async {
    final history = await ApiService.getMentalHistory();
    if (mounted) {
      setState(() => _history = history);
      _loadEmotionChartData();
    }
  }

  Future<void> _loadEmotionChartData() async {
    // Process history to create emotion distribution for chart
    final Map<String, int> emotionCounts = {};
    for (final item in _history) {
      final checkType = item['check_type'] ?? '';
      final emotion = checkType == 'voice' 
          ? (item['voice_emotion'] ?? '') 
          : (item['face_emotion'] ?? '');
      if (emotion.isNotEmpty) {
        emotionCounts[emotion] = (emotionCounts[emotion] ?? 0) + 1;
      }
    }
    
    if (mounted) {
      setState(() {
        _emotionChartData = emotionCounts.entries.map((e) => {
          'emotion': e.key,
          'count': e.value,
        }).toList();
      });
    }
  }

  Future<void> _startVoiceCheck() async {
    setState(() {
      _isVoiceRecording = true;
      _currentTranscript = '';
      _detectedEmotion = '';
      _tips = '';
    });

    await SpeechService.startListening(
      onResult: (text) {
        setState(() => _currentTranscript = text);
      },
      onDone: () async {
        setState(() {
          _isVoiceRecording = false;
          _isLoading = true;
        });
        
        if (_currentTranscript.isNotEmpty) {
          // Detect emotion from voice text
          final emotionResult = GeminiService.detectVoiceEmotion(_currentTranscript);
          final emotion = emotionResult['emotion'] as String;
          final confidence = emotionResult['confidence'] as double;
          
          // Generate tips
          final tips = await GeminiService.generateMentalHealthTips(emotion, 'voice');
          
          setState(() {
            _detectedEmotion = emotion;
            _confidence = confidence;
            _voiceText = _currentTranscript;
            _tips = tips;
            _emotionType = 'voice';
            _isLoading = false;
          });
          
          SpeechService.speak(
            'I detected that you\'re feeling $emotion. Here are some tips: $tips',
          );
          
          _loadHistory();
        } else {
          setState(() => _isLoading = false);
        }
      },
    );
  }

  Future<void> _stopVoiceCheck() async {
    await SpeechService.stopListening();
    setState(() => _isVoiceRecording = false);
  }

  Future<void> _startFaceCheck() async {
    setState(() {
      _isFaceAnalyzing = true;
      _detectedEmotion = '';
      _tips = '';
      _faceCaptureUrl = null;
    });
    
    SpeechService.speak('Capturing your face. Please look at the camera.');
    
    // In a real implementation, this would use the camera to capture a face image
    // For now, we'll call the API
    final result = await ApiService.mentalFaceStart();
    
    if (result['status'] == 'face_captured') {
      // Set the face capture URL for preview
      setState(() {
        _faceCaptureUrl = '${ApiService.baseUrl}/mental/face_capture?t=${DateTime.now().millisecondsSinceEpoch}';
        _isLoading = true;
      });
      
      final analyzeResult = await ApiService.mentalFaceAnalyze();
      
      setState(() {
        _detectedEmotion = analyzeResult['emotion'] ?? 'neutral';
        _confidence = (analyzeResult['confidence'] ?? 0.5).toDouble();
        _tips = analyzeResult['tips'] ?? '';
        _emotionType = 'face';
        _isFaceAnalyzing = false;
        _isLoading = false;
      });
      
      SpeechService.speak(
        'Based on your facial expression, I detected $_detectedEmotion. $_tips',
      );
      
      _loadHistory();
    } else {
      setState(() => _isFaceAnalyzing = false);
      SpeechService.speak('Failed to capture face. Please try again.');
    }
  }

  void _stopSpeaking() {
    SpeechService.stop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: const VoiceStopButton(),
      body: GradientBackground(
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _buildVoiceCard()),
                          const SizedBox(width: 12),
                          Expanded(child: _buildFaceCard()),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (_detectedEmotion.isNotEmpty) _buildResultsCard(),
                      if (_detectedEmotion.isNotEmpty) const SizedBox(height: 16),
                      if (_emotionChartData.isNotEmpty) ...[
                        _buildEmotionChart(),
                        const SizedBox(height: 16),
                      ],
                      _buildHistoryCard(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () {
                  SpeechService.speak('Returning to main assistant.');
                  Navigator.pop(context);
                },
              ),
              Expanded(
                child: ShaderMask(
                  shaderCallback: (bounds) => AppTheme.mentalGradient.createShader(bounds),
                  child: const Text(
                    'MENTAL HEALTH CHECKUP',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 48),
            ],
          ),
          Text(
            'Voice & Face emotion analysis',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVoiceCard() {
    return GradientCard(
      borderColor: AppTheme.diaryColor.withOpacity(0.5),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🎤', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'VOICE CHECK',
                  style: TextStyle(
                    color: AppTheme.mentalColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          if (_isVoiceRecording) ...[
            RecordingIndicator(text: 'Listening...', isRecording: true),
            if (_currentTranscript.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.darkBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _currentTranscript,
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
            const SizedBox(height: 12),
          ],
          
          GradientButton(
            text: _isVoiceRecording ? 'Stop' : 'Start Voice Check',
            icon: _isVoiceRecording ? Icons.stop : Icons.mic,
            gradient: _isVoiceRecording ? AppTheme.dangerGradient : AppTheme.diaryGradient,
            isLoading: _isLoading && _emotionType == 'voice',
            height: 44,
            onPressed: _isVoiceRecording ? _stopVoiceCheck : _startVoiceCheck,
          ),
        ],
      ),
    );
  }

  Widget _buildFaceCard() {
    return GradientCard(
      borderColor: AppTheme.medicalColor.withOpacity(0.5),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('😊', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'FACE CHECK',
                  style: TextStyle(
                    color: AppTheme.mentalColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          // Face preview with captured image
          Container(
            height: 100,
            decoration: BoxDecoration(
              color: AppTheme.darkBg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppTheme.medicalColor.withOpacity(0.3),
                style: BorderStyle.solid,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(7),
              child: _faceCaptureUrl != null
                  ? Image.network(
                      _faceCaptureUrl!,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                      errorBuilder: (context, error, stackTrace) => _buildFacePreviewPlaceholder(),
                    )
                  : _buildFacePreviewPlaceholder(),
            ),
          ),
          
          const SizedBox(height: 12),
          
          GradientButton(
            text: 'Capture Face',
            icon: Icons.camera_alt,
            gradient: AppTheme.medicalGradient,
            isLoading: _isFaceAnalyzing || (_isLoading && _emotionType == 'face'),
            height: 44,
            onPressed: _startFaceCheck,
          ),
        ],
      ),
    );
  }

  Widget _buildFacePreviewPlaceholder() {
    return Center(
      child: _isFaceAnalyzing
          ? const CircularProgressIndicator(color: AppTheme.medicalColor)
          : Text(
              '📷',
              style: TextStyle(
                fontSize: 32,
                color: Colors.white.withOpacity(0.3),
              ),
            ),
    );
  }

  Widget _buildEmotionChart() {
    if (_emotionChartData.isEmpty) return const SizedBox.shrink();
    
    final total = _emotionChartData.fold<int>(0, (sum, e) => sum + (e['count'] as int));
    
    // Define colors for each emotion
    final emotionColors = {
      'happy': const Color(0xFF4CAF50),
      'sad': const Color(0xFF2196F3),
      'angry': const Color(0xFFF44336),
      'surprised': const Color(0xFFFF9800),
      'fearful': const Color(0xFF9C27B0),
      'disgusted': const Color(0xFF795548),
      'neutral': const Color(0xFF607D8B),
      'excited': const Color(0xFFE91E63),
      'anxious': const Color(0xFFFF5722),
      'calm': const Color(0xFF00BCD4),
    };
    
    return GradientCard(
      borderColor: AppTheme.mentalColor.withOpacity(0.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('📊', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 12),
              Text(
                'EMOTION DISTRIBUTION',
                style: TextStyle(
                  color: AppTheme.mentalColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Simple bar chart
          ..._emotionChartData.map((item) {
            final emotion = item['emotion'] as String;
            final count = item['count'] as int;
            final percentage = total > 0 ? count / total : 0.0;
            final color = emotionColors[emotion] ?? AppTheme.mentalColor;
            final emoji = _emotionEmojis[emotion] ?? '😐';
            
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Text(emoji, style: const TextStyle(fontSize: 16)),
                          const SizedBox(width: 8),
                          Text(
                            emotion.toUpperCase(),
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '$count (${(percentage * 100).toStringAsFixed(0)}%)',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.7),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: percentage,
                      backgroundColor: Colors.white.withOpacity(0.1),
                      valueColor: AlwaysStoppedAnimation(color),
                      minHeight: 10,
                    ),
                  ),
                ],
              ),
            );
          }),
          
          // Total count
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.darkBg.withOpacity(0.5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Total checkups: $total',
                  style: TextStyle(
                    color: AppTheme.mentalColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultsCard() {
    final emoji = _emotionEmojis[_detectedEmotion] ?? '😐';
    
    return GradientCard(
      borderColor: AppTheme.mentalColor.withOpacity(0.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Text('📊', style: TextStyle(fontSize: 20)),
                  const SizedBox(width: 12),
                  Text(
                    'ANALYSIS RESULTS',
                    style: TextStyle(
                      color: AppTheme.mentalColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.stop, color: AppTheme.warning, size: 20),
                onPressed: _stopSpeaking,
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Emotion display
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.mentalColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.mentalColor),
            ),
            child: Column(
              children: [
                Text(emoji, style: const TextStyle(fontSize: 48)),
                const SizedBox(height: 8),
                Text(
                  _detectedEmotion.toUpperCase(),
                  style: TextStyle(
                    color: AppTheme.mentalColor,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                
                // Confidence bar
                Column(
                  children: [
                    Text(
                      'Confidence',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.6),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: _confidence,
                        backgroundColor: Colors.white.withOpacity(0.1),
                        valueColor: AlwaysStoppedAnimation(AppTheme.mentalColor),
                        minHeight: 8,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${(_confidence * 100).toStringAsFixed(0)}%',
                      style: TextStyle(
                        color: AppTheme.mentalColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Spoken text (for voice analysis)
          if (_voiceText.isNotEmpty && _emotionType == 'voice') ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.darkBg.withOpacity(0.5),
                borderRadius: BorderRadius.circular(8),
                border: Border(
                  left: BorderSide(color: AppTheme.medicalColor, width: 3),
                ),
              ),
              child: Text(
                '"$_voiceText"',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 13,
                  fontStyle: FontStyle.italic,
                  height: 1.5,
                ),
              ),
            ),
          ],
          
          // Tips
          if (_tips.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.diaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.diaryColor.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '💡 Wellness Tips',
                    style: TextStyle(
                      color: AppTheme.diaryColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _tips,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 13,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHistoryCard() {
    return GradientCard(
      borderColor: Colors.white.withOpacity(0.1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('📜', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 12),
              Text(
                'CHECKUP HISTORY',
                style: TextStyle(
                  color: AppTheme.mentalColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          if (_history.isEmpty)
            const EmptyState(
              icon: '🧠',
              title: 'No checkups yet',
              subtitle: 'Start with a voice or face check!',
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _history.length.clamp(0, 5),
              itemBuilder: (context, index) {
                final item = _history[index];
                return _buildHistoryItem(item);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildHistoryItem(dynamic item) {
    final date = item['date'] ?? '';
    final time = item['time'] ?? '';
    final checkType = item['check_type'] ?? '';
    final voiceEmotion = item['voice_emotion'] ?? '';
    final faceEmotion = item['face_emotion'] ?? '';
    final tips = item['tips'] ?? '';
    
    final emotion = checkType == 'voice' ? voiceEmotion : faceEmotion;
    final emoji = _emotionEmojis[emotion] ?? '😐';
    final icon = checkType == 'voice' ? '🎤' : '😊';

    String formattedDate = date;
    try {
      final parsedDate = DateTime.parse(date);
      formattedDate = DateFormat('MMM d, yyyy').format(parsedDate);
    } catch (_) {}

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.darkBg.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 8),
          Text(emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$formattedDate at $time',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 11,
                  ),
                ),
                Text(
                  emotion.isNotEmpty ? emotion.toUpperCase() : 'Unknown',
                  style: TextStyle(
                    color: AppTheme.mentalColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (tips.isNotEmpty)
                  Text(
                    tips,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 11,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
