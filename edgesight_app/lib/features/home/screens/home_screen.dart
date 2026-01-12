import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/providers/app_state_provider.dart';
import '../../../core/services/speech_service.dart';
import '../../../core/services/gemini_service.dart';
import '../../../core/services/settings_service.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../diary/screens/diary_screen.dart';
import '../../medical/screens/medical_screen.dart';
import '../../mental_health/screens/mental_health_screen.dart';
import '../../parental/screens/parental_screen.dart';
import '../../ocr/screens/ocr_screen.dart';
import '../../object_detection/screens/object_detection_screen.dart';
import '../../location/screens/location_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  bool _isListening = false;
  bool _isSpeaking = false;
  String _currentTranscript = '';
  final List<Map<String, dynamic>> _messages = [];
  final ScrollController _scrollController = ScrollController();
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    SpeechService.initialize();
    
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _toggleListening() async {
    if (_isListening) {
      await SpeechService.stopListening();
      setState(() => _isListening = false);
      _pulseController.stop();
      
      if (_currentTranscript.isNotEmpty) {
        _processUserInput(_currentTranscript);
      }
    } else {
      setState(() {
        _isListening = true;
        _currentTranscript = '';
      });
      _pulseController.repeat(reverse: true);
      
      await SpeechService.startListening(
        onResult: (text) {
          setState(() => _currentTranscript = text);
        },
        listenContinuously: true, // Keep listening until manually stopped
        onDone: () {
          // This won't be called when listenContinuously is true
          setState(() => _isListening = false);
          _pulseController.stop();
          if (_currentTranscript.isNotEmpty) {
            _processUserInput(_currentTranscript);
          }
        },
      );
    }
  }

  Future<void> _processUserInput(String text) async {
    // Add user message
    setState(() {
      _messages.add({
        'type': 'user',
        'text': text,
        'timestamp': DateTime.now(),
      });
    });
    _scrollToBottom();

    // Check for navigation commands
    final lowerText = text.toLowerCase();
    if (lowerText.contains('diary') || lowerText.contains('journal')) {
      _navigateTo(const DiaryScreen(), 'Opening AI Diary...');
      return;
    }
    if (lowerText.contains('medical') || lowerText.contains('health tip')) {
      _navigateTo(const MedicalScreen(), 'Opening Medical Assistance...');
      return;
    }
    if (lowerText.contains('mental') || lowerText.contains('mood') || lowerText.contains('emotion')) {
      _navigateTo(const MentalHealthScreen(), 'Opening Mental Health Checkup...');
      return;
    }
    if (lowerText.contains('parental') || lowerText.contains('usage') || lowerText.contains('analytics')) {
      _navigateTo(const ParentalScreen(), 'Opening Parental Mode...');
      return;
    }
    if (lowerText.contains('ocr') || lowerText.contains('scan text') || lowerText.contains('read text')) {
      _navigateTo(const OcrScreen(), 'Opening OCR Scanner...');
      return;
    }
    if (lowerText.contains('object') || lowerText.contains('detect') || lowerText.contains('identify')) {
      _navigateTo(const ObjectDetectionScreen(), 'Opening Object Detection...');
      return;
    }
    if (lowerText.contains('location') || lowerText.contains('navigate') || lowerText.contains('where am i') || lowerText.contains('gps')) {
      _navigateTo(const LocationScreen(), 'Opening Location Tracker...');
      return;
    }

    // Get AI response
    setState(() {
      _messages.add({
        'type': 'ai',
        'text': '...',
        'isLoading': true,
        'timestamp': DateTime.now(),
      });
    });
    _scrollToBottom();

    try {
      final response = await GeminiService.chat(text);
      setState(() {
        _messages.removeLast();
        _messages.add({
          'type': 'ai',
          'text': response,
          'timestamp': DateTime.now(),
        });
      });
      _scrollToBottom();

      // Speak the response
      setState(() => _isSpeaking = true);
      await SpeechService.speak(response);
      setState(() => _isSpeaking = false);
    } catch (e) {
      setState(() {
        _messages.removeLast();
        _messages.add({
          'type': 'ai',
          'text': 'Sorry, I encountered an error: $e',
          'timestamp': DateTime.now(),
        });
      });
    }
  }

  void _navigateTo(Widget screen, String message) {
    SpeechService.speak(message);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _stopSpeaking() {
    SpeechService.stop();
    setState(() => _isSpeaking = false);
  }

  void _clearChat() {
    setState(() {
      _messages.clear();
      _currentTranscript = '';
    });
  }

  void _showSettingsDialog() {
    final ipController = TextEditingController(text: SettingsService.getBackendIp());
    final portController = TextEditingController(text: SettingsService.getBackendPort().toString());
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: AppTheme.primaryPurple.withOpacity(0.3)),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.primaryPurple.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.settings, color: Colors.white),
            ),
            const SizedBox(width: 12),
            const Text(
              'Server Settings',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Configure the backend server connection',
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: ipController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'IP Address',
                labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                hintText: '192.168.0.105',
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                prefixIcon: Icon(Icons.computer, color: AppTheme.primaryPurple),
                filled: true,
                fillColor: Colors.white.withOpacity(0.1),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppTheme.primaryPurple),
                ),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: portController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Port',
                labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                hintText: '5000',
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                prefixIcon: Icon(Icons.lan, color: AppTheme.primaryPurple),
                filled: true,
                fillColor: Colors.white.withOpacity(0.1),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppTheme.primaryPurple),
                ),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.info.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppTheme.info.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: AppTheme.info, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Current: ${SettingsService.getBackendUrl()}',
                      style: TextStyle(
                        color: AppTheme.info,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await SettingsService.resetToDefaults();
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Reset to default: ${SettingsService.getBackendUrl()}'),
                  backgroundColor: AppTheme.info,
                ),
              );
              setState(() {});
            },
            child: Text(
              'Reset',
              style: TextStyle(color: Colors.white.withOpacity(0.7)),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Cancel',
              style: TextStyle(color: Colors.white.withOpacity(0.7)),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              final ip = ipController.text.trim();
              final port = int.tryParse(portController.text.trim()) ?? 5000;
              
              if (ip.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Please enter an IP address'),
                    backgroundColor: AppTheme.error,
                  ),
                );
                return;
              }
              
              await SettingsService.setBackendIp(ip);
              await SettingsService.setBackendPort(port);
              
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Server updated: ${SettingsService.getBackendUrl()}'),
                  backgroundColor: AppTheme.success,
                ),
              );
              setState(() {});
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryPurple,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Save',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _useSuggestion(String text) {
    _processUserInput(text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        useAnimatedGradient: true,
        child: SafeArea(
          child: Column(
            children: [
              _buildTopBar(),
              Expanded(
                child: _messages.isEmpty
                    ? _buildWelcomeContent()
                    : _buildChatContent(),
              ),
              if (_isListening) _buildListeningIndicator(),
              _buildBottomControls(),
            ],
          ),
        ),
      ),
      drawer: _buildDrawer(),
      floatingActionButton: _isSpeaking
          ? FloatingActionButton(
              onPressed: _stopSpeaking,
              backgroundColor: AppTheme.error,
              child: const Icon(Icons.stop, color: Colors.white),
            )
          : null,
    );
  }

  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu, color: Colors.white),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [Colors.white, Color(0xFFE0E7FF)],
                  ).createShader(bounds),
                  child: const Text(
                    'MICRO',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 3,
                      color: Colors.white,
                    ),
                  ),
                ),
                Text(
                  'AI Voice Assistant',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
          StatusIndicator(
            text: 'Online',
            isActive: true,
            activeColor: AppTheme.success,
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white),
            onPressed: () => _showSettingsDialog(),
            tooltip: 'Settings',
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Competition Badges
          _buildBadgesSection(),
          const SizedBox(height: 24),
          
          // Welcome Card
          GradientCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.primaryPurple.withOpacity(0.4),
                            blurRadius: 16,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Text(
                          'M',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Hello! I\'m MICRO',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Your AI-powered assistant',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white.withOpacity(0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                
                // Tech Stack Section
                Text(
                  'TECH STACK',
                  style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withOpacity(0.5),
                  ),
                ),
                const SizedBox(height: 12),
                _buildTechStackRow(),
                const SizedBox(height: 24),
                
                // Quick Access Grid inside card
                Text(
                  'QUICK ACCESS',
                  style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withOpacity(0.5),
                  ),
                ),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.5,
                  children: [
                    _buildQuickAccessItem(
                      '📔',
                      'Diary',
                      AppTheme.diaryGradient,
                      () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DiaryScreen())),
                    ),
                    _buildQuickAccessItem(
                      '🏥',
                      'Medical',
                      AppTheme.medicalGradient,
                      () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MedicalScreen())),
                    ),
                    _buildQuickAccessItem(
                      '🧠',
                      'Mental',
                      AppTheme.mentalGradient,
                      () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MentalHealthScreen())),
                    ),
                    _buildQuickAccessItem(
                      '�',
                      'Location',
                      const LinearGradient(colors: [Color(0xFF0EA5E9), Color(0xFF0284C7)]),
                      () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LocationScreen())),
                    ),
                    _buildQuickAccessItem(
                      '📝',
                      'OCR',
                      const LinearGradient(colors: [Color(0xFF10B981), Color(0xFF059669)]),
                      () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OcrScreen())),
                    ),
                    _buildQuickAccessItem(
                      '🎯',
                      'Detect',
                      const LinearGradient(colors: [Color(0xFFF97316), Color(0xFFEA580C)]),
                      () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ObjectDetectionScreen())),
                    ),
                    _buildQuickAccessItem(
                      '👨‍👩‍👧',
                      'Parental',
                      const LinearGradient(colors: [Color(0xFFD946EF), Color(0xFFC026D3)]),
                      () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ParentalScreen())),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadgesSection() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        _buildBadge('🏆', 'AI-Powered', 'Gemini Integration'),
        _buildBadge('⚡', 'FPGA Accelerated', 'Real-time Processing'),
        _buildBadge('🎯', 'Multi-Modal', 'Voice + Vision'),
        _buildBadge('🚀', 'Production Ready', 'Enterprise Grade'),
      ],
    );
  }

  Widget _buildTechStackRow() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        _buildTechItem('🧠', 'Gemini'),
        _buildTechItem('⚡', 'FPGA'),
        _buildTechItem('👁️', 'OpenCV'),
        _buildTechItem('📝', 'OCR'),
        _buildTechItem('🎯', 'YOLO'),
      ],
    );
  }

  Widget _buildTechItem(String icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(icon, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAccessItem(String icon, String title, Gradient gradient, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(icon, style: const TextStyle(fontSize: 28)),
            const SizedBox(height: 6),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(String icon, String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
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
              child: Text(icon, style: const TextStyle(fontSize: 20)),
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestionChip(String text) {
    return GestureDetector(
      onTap: () => _useSuggestion(text),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: Colors.white.withOpacity(0.2)),
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildModulesGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'QUICK ACCESS',
          style: TextStyle(
            fontSize: 12,
            letterSpacing: 1.5,
            fontWeight: FontWeight.w600,
            color: Colors.white.withOpacity(0.5),
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.4,
          children: [
            _buildModuleCard(
              '📔',
              'AI Diary',
              'Voice journaling',
              AppTheme.diaryGradient,
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DiaryScreen())),
            ),
            _buildModuleCard(
              '🏥',
              'Medical',
              'Health tips',
              AppTheme.medicalGradient,
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MedicalScreen())),
            ),
            _buildModuleCard(
              '🧠',
              'Mental Health',
              'Mood check',
              AppTheme.mentalGradient,
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MentalHealthScreen())),
            ),
            _buildModuleCard(
              '👨‍👩‍👧',
              'Parental',
              'Usage stats',
              const LinearGradient(colors: [Color(0xFFD946EF), Color(0xFFC026D3)]),
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ParentalScreen())),
            ),
            _buildModuleCard(
              '📝',
              'OCR Scanner',
              'Text recognition',
              const LinearGradient(colors: [Color(0xFF10B981), Color(0xFF059669)]),
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OcrScreen())),
            ),
            _buildModuleCard(
              '🎯',
              'Detection',
              'Object identify',
              const LinearGradient(colors: [Color(0xFFF97316), Color(0xFFEA580C)]),
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ObjectDetectionScreen())),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildModuleCard(
    String icon,
    String title,
    String subtitle,
    LinearGradient gradient,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: gradient.colors.first.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(icon, style: const TextStyle(fontSize: 28)),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatContent() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: _messages.length,
      itemBuilder: (context, index) {
        final message = _messages[index];
        final isUser = message['type'] == 'user';
        final isLoading = message['isLoading'] == true;

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
            children: [
              Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.75,
                ),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isUser
                      ? AppTheme.primaryPurple.withOpacity(0.8)
                      : Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(20),
                    topRight: const Radius.circular(20),
                    bottomLeft: Radius.circular(isUser ? 20 : 6),
                    bottomRight: Radius.circular(isUser ? 6 : 20),
                  ),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.1),
                  ),
                ),
                child: isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        message['text'],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          height: 1.4,
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildListeningIndicator() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          RecordingIndicator(
            text: 'Listening...',
            isRecording: _isListening,
          ),
          if (_currentTranscript.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _currentTranscript,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBottomControls() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            children: [
              if (_messages.isNotEmpty)
                IconButton(
                  onPressed: _clearChat,
                  icon: const Icon(Icons.delete_outline, color: Colors.white70),
                ),
              const Spacer(),
              AnimatedBuilder(
                animation: _pulseAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _isListening ? _pulseAnimation.value : 1.0,
                    child: GestureDetector(
                      onTap: _toggleListening,
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          gradient: _isListening
                              ? AppTheme.dangerGradient
                              : AppTheme.primaryGradient,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: (_isListening
                                      ? AppTheme.error
                                      : AppTheme.primaryPurple)
                                  .withOpacity(0.4),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Icon(
                          _isListening ? Icons.stop : Icons.mic,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                    ),
                  );
                },
              ),
              const Spacer(),
              const SizedBox(width: 48), // Balance spacing
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _isListening ? 'Tap to stop' : 'Tap to speak',
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: AppTheme.darkBg,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: Text(
                        'M',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'MICRO',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'AI Assistant',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.6),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(color: Colors.white10),
            _buildDrawerItem(Icons.home, 'Voice Assistant', () => Navigator.pop(context)),
            _buildDrawerItem(Icons.book, 'AI Diary', () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (_) => const DiaryScreen()));
            }),
            _buildDrawerItem(Icons.medical_services, 'Medical Assistance', () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (_) => const MedicalScreen()));
            }),
            _buildDrawerItem(Icons.psychology, 'Mental Health', () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (_) => const MentalHealthScreen()));
            }),
            _buildDrawerItem(Icons.family_restroom, 'Parental Mode', () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (_) => const ParentalScreen()));
            }),
            _buildDrawerItem(Icons.document_scanner, 'OCR Scanner', () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (_) => const OcrScreen()));
            }),
            _buildDrawerItem(Icons.search, 'Object Detection', () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (_) => const ObjectDetectionScreen()));
            }),
            const Spacer(),
            Container(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: AppTheme.success,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.success.withOpacity(0.6),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'System Online',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: Colors.white70, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: onTap,
    );
  }
}
