import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../services/module_manager.dart';
import '../services/database_service.dart';
import '../widgets/gradient_background.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MainChatScreen extends StatefulWidget {
  const MainChatScreen({Key? key}) : super(key: key);

  @override
  State<MainChatScreen> createState() => _MainChatScreenState();
}

class _MainChatScreenState extends State<MainChatScreen> {
  final FlutterTts _flutterTts = FlutterTts();
  final FlutterSoundRecorder _audioRecorder = FlutterSoundRecorder();
  final ScrollController _scrollController = ScrollController();
  final ModuleManager _moduleManager = ModuleManager.instance;
  final DatabaseService _db = DatabaseService.instance;
  
  List<ChatMessage> messages = [];
  String userId = 'default_user';
  bool isSpeaking = false;
  String? _audioPath;
  bool _recorderInitialized = false;
  bool _isRecording = false;

  @override
  void initState() {
    super.initState();
    _initUser();
    _initTts();
    _initRecorder();
    _loadChatHistory();
    _speak("Welcome to Edge Sight AI. You can say open diary, mental assist, medical support, parental mode, settings, OCR, or detect objects.");
  }

  Future<void> _initUser() async {
    final prefs = await SharedPreferences.getInstance();
    userId = prefs.getString('user_id') ?? 'default_user';
  }

  Future<void> _initTts() async {
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setSpeechRate(1.0);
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

  Future<void> _loadChatHistory() async {
    final history = await _db.getChatHistory(userId, limit: 20);
    setState(() {
      messages = history.reversed.map((row) {
        return [
          ChatMessage(text: row['message'] as String, isUser: true),
          ChatMessage(text: row['response'] as String, isUser: false),
        ];
      }).expand((list) => list).toList();
    });
  }

  Future<void> _speak(String text) async {
    if (text.isNotEmpty) {
      setState(() {
        isSpeaking = true;
      });
      await _flutterTts.speak(text);
      await Future.delayed(Duration(milliseconds: text.length * 50));
      setState(() {
        isSpeaking = false;
      });
    }
  }

  Future<void> _startRecording() async {
    if (!_recorderInitialized) return;

    final dir = await getTemporaryDirectory();
    _audioPath = '${dir.path}/audio_${DateTime.now().millisecondsSinceEpoch}.wav';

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

    if (_audioPath != null) {
      try {
        final apiService = Provider.of<ApiService>(context, listen: false);
        final response = await apiService.stopRecording(_audioPath!);

        if (response.isNotEmpty && response.containsKey('text')) {
          final userText = response['text'] as String;
          final aiResponse = response['response'] as String;

          // Check if this is a module switch command
          final targetModule = _moduleManager.parseCommand(userText);
          
          if (targetModule != null && targetModule != 'chat') {
            await _speak("Switching to ${_moduleManager.getModuleDisplayName()}");
            await _db.saveChatMessage(userId, userText, "Navigating to $targetModule");
            
            // Navigate to the appropriate module
            if (targetModule == 'diary') {
              Navigator.pushNamed(context, '/diary');
            } else if (targetModule == 'emotional') {
              Navigator.pushNamed(context, '/emotional');
            } else if (targetModule == 'parental') {
              Navigator.pushNamed(context, '/parental');
            } else if (targetModule == 'medical') {
              Navigator.pushNamed(context, '/medical');
            } else if (targetModule == 'settings') {
              Navigator.pushNamed(context, '/settings');
            } else if (targetModule == 'ocr') {
              Navigator.pushNamed(context, '/ocr');
            } else if (targetModule == 'detect') {
              Navigator.pushNamed(context, '/detect');
            }
          } else {
            // Regular chat conversation
            setState(() {
              messages.add(ChatMessage(text: userText, isUser: true));
              messages.add(ChatMessage(text: aiResponse, isUser: false));
            });

            await _db.saveChatMessage(userId, userText, aiResponse);
            await _speak(aiResponse);

            _scrollController.animateTo(
              _scrollController.position.maxScrollExtent + 100,
              duration: Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          }
        }
      } catch (e) {
        print('Error processing audio: $e');
        await _speak("Sorry, I couldn't process that. Please try again.");
      }
    }
  }

  @override
  void dispose() {
    _flutterTts.stop();
    _scrollController.dispose();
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
              _buildChatArea(),
              _buildControlPanel(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(20),
      child: Column(
        children: [
          Text(
            'EDGE SIGHT AI',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 8),
          Text(
            _moduleManager.getModuleDisplayName(),
            style: TextStyle(
              fontSize: 16,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatArea() {
    return Expanded(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.3),
          borderRadius: BorderRadius.circular(20),
        ),
        child: messages.isEmpty
            ? Center(
                child: Text(
                  'Say "Hold to Talk" to start\nor use module buttons below',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
              )
            : ListView.builder(
                controller: _scrollController,
                padding: EdgeInsets.all(16),
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  return _buildMessageBubble(messages[index]);
                },
              ),
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 4),
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: message.isUser
              ? Colors.blue.withOpacity(0.8)
              : Colors.grey.withOpacity(0.6),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          message.text,
          style: TextStyle(
            color: Colors.white,
            fontSize: 15,
          ),
        ),
      ),
    );
  }

  Widget _buildControlPanel() {
    return Container(
      padding: EdgeInsets.all(20),
      child: Column(
        children: [
          // Voice button
          GestureDetector(
            onLongPressStart: (_) => _startRecording(),
            onLongPressEnd: (_) => _stopRecording(),
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _isRecording ? Colors.red : Colors.blue,
                boxShadow: [
                  BoxShadow(
                    color: (_isRecording ? Colors.red : Colors.blue)
                        .withOpacity(0.5),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Icon(
                _isRecording ? Icons.mic : Icons.mic_none,
                color: Colors.white,
                size: 40,
              ),
            ),
          ),
          SizedBox(height: 12),
          Text(
            _isRecording ? 'Recording...' : 'Hold to Talk',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 20),
          // Module buttons
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: [
              _buildModuleButton('Diary', Icons.book, '/diary'),
              _buildModuleButton('Emotional', Icons.favorite, '/emotional'),
              _buildModuleButton('Medical', Icons.medical_services, '/medical'),
              _buildModuleButton('Parental', Icons.shield, '/parental'),
              _buildModuleButton('OCR', Icons.text_fields, '/ocr'),
              _buildModuleButton('Detect', Icons.camera, '/detect'),
              _buildModuleButton('Settings', Icons.settings, '/settings'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildModuleButton(String label, IconData icon, String route) {
    return ElevatedButton.icon(
      onPressed: () => Navigator.pushNamed(context, route),
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white.withOpacity(0.2),
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
    );
  }
}

class ChatMessage {
  final String text;
  final bool isUser;

  ChatMessage({required this.text, required this.isUser});
}
