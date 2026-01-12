import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/database_service.dart';
import '../widgets/gradient_background.dart';

class EmotionalScreen extends StatefulWidget {
  const EmotionalScreen({Key? key}) : super(key: key);

  @override
  State<EmotionalScreen> createState() => _EmotionalScreenState();
}

class _EmotionalScreenState extends State<EmotionalScreen> {
  final FlutterTts _flutterTts = FlutterTts();
  final FlutterSoundRecorder _audioRecorder = FlutterSoundRecorder();
  final DatabaseService _db = DatabaseService.instance;
  
  String userId = 'default_user';
  String? _audioPath;
  bool _recorderInitialized = false;
  bool _isRecording = false;
  String _currentResponse = '';
  List<Map<String, dynamic>> _recentLogs = [];

  @override
  void initState() {
    super.initState();
    _initUser();
    _initTts();
    _initRecorder();
    _loadRecentLogs();
    _speak("Mental and emotional support mode. Tell me how you're feeling.");
  }

  Future<void> _initUser() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      userId = prefs.getString('user_id') ?? 'default_user';
    });
  }

  Future<void> _initTts() async {
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setSpeechRate(0.9);
    await _flutterTts.setVolume(1.0);
  }

  Future<void> _initRecorder() async {
    final status = await Permission.microphone.request();
    if (status != PermissionStatus.granted) {
      throw 'Microphone permission not granted';
    }
    await _audioRecorder.openRecorder();
    setState(() {
      _recorderInitialized = true;
    });
  }

  Future<void> _loadRecentLogs() async {
    final logs = await _db.getEmotionLogs(userId, limit: 10);
    setState(() {
      _recentLogs = logs;
    });
  }

  Future<void> _speak(String text) async {
    if (text.isNotEmpty) {
      await _flutterTts.speak(text);
    }
  }

  Future<void> _startRecording() async {
    if (!_recorderInitialized) return;

    final dir = await getTemporaryDirectory();
    _audioPath = '${dir.path}/emotion_${DateTime.now().millisecondsSinceEpoch}.wav';

    await _audioRecorder.startRecorder(
      toFile: _audioPath,
      codec: Codec.pcm16WAV,
    );

    setState(() {
      _isRecording = true;
    });
  }

  Future<void> _stopRecording() async {
    if (!_recorderInitialized) return;

    await _audioRecorder.stopRecorder();
    setState(() {
      _isRecording = false;
    });

    await _processEmotionalInput();
  }

  Future<void> _processEmotionalInput() async {
    // Placeholder: In production, call backend API for emotion analysis
    // Mock emotional response
    final mockEmotion = "anxious";
    final mockContext = "User feeling stressed about work";
    final mockResponse = "I understand that you're feeling anxious. Remember to take deep breaths. It's okay to take breaks when you need them. You're doing your best, and that's what matters.";
    
    await _db.saveEmotionLog(userId, mockEmotion, mockContext, mockResponse);
    
    setState(() {
      _currentResponse = mockResponse;
    });
    
    await _loadRecentLogs();
    await _speak(mockResponse);
  }

  @override
  void dispose() {
    _flutterTts.stop();
    if (_recorderInitialized) {
      _audioRecorder.closeRecorder();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              _buildContent(),
              _buildControls(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(20),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'EMOTIONAL SUPPORT',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                'We\'re here to listen',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Expanded(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 16),
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.3),
          borderRadius: BorderRadius.circular(20),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_currentResponse.isNotEmpty) ...[
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.pink.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.favorite, color: Colors.pink[200], size: 30),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _currentResponse,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20),
                Divider(color: Colors.white30),
                SizedBox(height: 20),
              ],
              Text(
                'Recent Sessions:',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 10),
              if (_recentLogs.isEmpty)
                Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      'No emotional logs yet.\nShare your feelings with me.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70),
                    ),
                  ),
                )
              else
                ..._recentLogs.map((log) => _buildLogCard(log)).toList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogCard(Map<String, dynamic> log) {
    final timestamp = DateTime.fromMillisecondsSinceEpoch(log['timestamp'] as int);
    final dateStr = '${timestamp.day}/${timestamp.month}/${timestamp.year}';
    
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.emoji_emotions,
                color: Colors.yellow,
                size: 18,
              ),
              SizedBox(width: 8),
              Text(
                log['emotion'] ?? 'Unknown',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Spacer(),
              Text(
                dateStr,
                style: TextStyle(
                  color: Colors.white60,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          SizedBox(height: 6),
          Text(
            log['context'] ?? '',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildControls() {
    return Container(
      padding: EdgeInsets.all(20),
      child: Column(
        children: [
          GestureDetector(
            onLongPressStart: (_) => _startRecording(),
            onLongPressEnd: (_) => _stopRecording(),
            child: Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _isRecording ? Colors.red : Colors.pink,
                boxShadow: [
                  BoxShadow(
                    color: (_isRecording ? Colors.red : Colors.pink)
                        .withOpacity(0.5),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Icon(
                _isRecording ? Icons.mic : Icons.mic_none,
                color: Colors.white,
                size: 35,
              ),
            ),
          ),
          SizedBox(height: 10),
          Text(
            _isRecording ? 'Listening...' : 'Hold to share your feelings',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
