import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../widgets/gradient_background.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FlutterTts _flutterTts = FlutterTts();
  final FlutterSoundRecorder _audioRecorder = FlutterSoundRecorder();
  final ScrollController _scrollController = ScrollController();
  List<ChatMessage> messages = [];
  int lastSeq = 0;
  bool isSpeaking = false;
  String? _audioPath;
  bool _recorderInitialized = false;

  @override
  void initState() {
    super.initState();
    _initRecorder();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final apiService = Provider.of<ApiService>(context, listen: false);
      apiService.startPolling();
      _startMessagePolling();
    });
  }

  void _initTts() async {
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setSpeechRate(1.0);
    await _flutterTts.setVolume(1.0);
  }

  void _initRecorder() async {
    await _audioRecorder.openRecorder();
    _recorderInitialized = true;
  }

  void _startMessagePolling() {
    Future.delayed(Duration(seconds: 1), () {
      if (mounted) {
        _checkForNewMessages();
        _startMessagePolling();
      }
    });
  }

  void _checkForNewMessages() async {
    final apiService = Provider.of<ApiService>(context, listen: false);
    if (apiService.replySeq > lastSeq) {
      lastSeq = apiService.replySeq;
      
      if (apiService.lastTranscript.isNotEmpty) {
        setState(() {
          messages.add(ChatMessage(
            text: apiService.lastTranscript,
            isUser: true,
          ));
        });
      }
      
      if (apiService.lastReply.isNotEmpty) {
        setState(() {
          messages.add(ChatMessage(
            text: apiService.lastReply,
            isUser: false,
          ));
        });
        
        // Speak the reply
        _speak(apiService.lastReply);
        
        // Auto scroll
        Future.delayed(Duration(milliseconds: 300), () {
          if (_scrollController.hasClients) {
            _scrollController.animateTo(
              _scrollController.position.maxScrollExtent,
              duration: Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          }
        });
      }
    }
  }

  void _speak(String text) async {
    setState(() => isSpeaking = true);
    await _flutterTts.speak(text);
    setState(() => isSpeaking = false);
  }

  void _stopSpeech() async {
    await _flutterTts.stop();
    setState(() => isSpeaking = false);
  }

  @override
  void dispose() {
    Provider.of<ApiService>(context, listen: false).stopPolling();
    _flutterTts.stop();
    if (_recorderInitialized) {
      _audioRecorder.closeRecorder();
    }
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _startRecording() async {
    if (!_recorderInitialized) return;
    
    // Request permission
    final status = await Permission.microphone.request();
    if (!status.isGranted) {
      print('Microphone permission denied');
      return;
    }

    try {
      final apiService = Provider.of<ApiService>(context, listen: false);
      await apiService.startRecording();

      // Get temporary directory
      final directory = await getTemporaryDirectory();
      _audioPath = '${directory.path}/audio_${DateTime.now().millisecondsSinceEpoch}.wav';

      // Start recording
      await _audioRecorder.startRecorder(
        toFile: _audioPath,
        codec: Codec.pcm16WAV,
      );
    } catch (e) {
      print('Error starting recording: $e');
    }
  }

  Future<void> _stopRecording() async {
    if (!_recorderInitialized) return;
    
    try {
      await _audioRecorder.stopRecorder();
      
      if (_audioPath != null) {
        final apiService = Provider.of<ApiService>(context, listen: false);
        await apiService.stopRecording(_audioPath!);
      }
    } catch (e) {
      print('Error stopping recording: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final apiService = Provider.of<ApiService>(context);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Top Bar
              _buildTopBar(context, apiService),
              
              // Content Area
              Expanded(
                child: SingleChildScrollView(
                  controller: _scrollController,
                  padding: EdgeInsets.all(20),
                  child: Column(
                    children: [
                      // Competition Badges
                      _buildCompetitionBadges(),
                      SizedBox(height: 20),
                      
                      // Welcome Card (show only if no messages)
                      if (messages.isEmpty) _buildWelcomeCard(size),
                      
                      // Chat Messages
                      ...messages.map((msg) => _buildChatBubble(msg, size)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: isSpeaking
          ? FloatingActionButton(
              onPressed: _stopSpeech,
              backgroundColor: Colors.red,
              child: Icon(Icons.stop),
            )
          : null,
    );
  }

  Widget _buildTopBar(BuildContext context, ApiService apiService) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        border: Border(
          bottom: BorderSide(color: Colors.white.withOpacity(0.1)),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'EDGE SIGHT',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                'Voice Assistant',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
          GestureDetector(
            onTapDown: (_) => _startRecording(),
            onTapUp: (_) => _stopRecording(),
            onTapCancel: () => _stopRecording(),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: apiService.isRecording
                    ? Colors.red.withOpacity(0.8)
                    : Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.white.withOpacity(0.2),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    apiService.isRecording ? Icons.mic : Icons.mic_none,
                    color: Colors.white,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    apiService.isRecording ? 'Recording...' : 'Hold to Talk',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompetitionBadges() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      children: [
        _buildBadge('🏆', 'FPGA', 'Accelerated'),
        _buildBadge('🎯', 'YOLO', 'Detection'),
        _buildBadge('🚀', 'Real-time', 'Processing'),
      ],
    );
  }

  Widget _buildBadge(String icon, String title, String subtitle) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.15)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(icon, style: TextStyle(fontSize: 20)),
            ),
          ),
          SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeCard(Size size) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF667eea), Color(0xFF764ba2)],
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Center(
              child: Text(
                'M',
                style: TextStyle(
                  fontSize: 35,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          SizedBox(height: 20),
          Text(
            'Welcome to EDGE SIGHT',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Voice Assistant • OCR Scanner • Object Detection',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white70,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 20),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: [
              _buildSuggestionChip('Open OCR Scanner', () {
                Navigator.pushNamed(context, '/ocr');
              }),
              _buildSuggestionChip('Object Detection', () {
                Navigator.pushNamed(context, '/detect');
              }),
              _buildSuggestionChip('What can you do?', () {}),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestionChip(String text, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.2)),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w500,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildChatBubble(ChatMessage message, Size size) {
    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.only(bottom: 15),
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints: BoxConstraints(maxWidth: size.width * 0.75),
        decoration: BoxDecoration(
          color: message.isUser
              ? Color(0xFF667eea).withOpacity(0.9)
              : Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: Colors.white.withOpacity(0.1),
          ),
        ),
        child: Text(
          message.text,
          style: TextStyle(
            color: Colors.white,
            fontSize: 15,
            height: 1.4,
          ),
        ),
      ),
    );
  }
}

class ChatMessage {
  final String text;
  final bool isUser;

  ChatMessage({required this.text, required this.isUser});
}
