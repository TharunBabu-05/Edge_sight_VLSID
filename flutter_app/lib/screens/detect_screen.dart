import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../widgets/gradient_background.dart';
import 'package:flutter_tts/flutter_tts.dart';

class DetectScreen extends StatefulWidget {
  const DetectScreen({Key? key}) : super(key: key);

  @override
  State<DetectScreen> createState() => _DetectScreenState();
}

class _DetectScreenState extends State<DetectScreen> {
  final FlutterTts _flutterTts = FlutterTts();
  String detectionText = '';
  String imageUrl = '';
  bool hasCaptured = false;
  bool hasSpoken = false;
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    _initTts();
    _startCapture();
  }

  void _initTts() async {
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setSpeechRate(1.0);
    await _flutterTts.setVolume(1.0);
  }

  void _startCapture() async {
    if (!hasCaptured) {
      hasCaptured = true;
      final apiService = Provider.of<ApiService>(context, listen: false);
      
      await apiService.detectCapture();
      
      await Future.delayed(Duration(milliseconds: 800));
      
      setState(() {
        imageUrl = apiService.getDetectImageUrl();
      });
      
      _startPolling();
    }
  }

  void _startPolling() {
    _pollTimer = Timer.periodic(Duration(milliseconds: 1200), (timer) async {
      final apiService = Provider.of<ApiService>(context, listen: false);
      
      // Update image
      setState(() {
        imageUrl = apiService.getDetectImageUrl();
      });
      
      // Get detection text
      final text = await apiService.getDetectText();
      
      if (text.trim().isNotEmpty && !hasSpoken) {
        hasSpoken = true;
        timer.cancel();
        
        setState(() {
          detectionText = text;
        });
        
        // Speak the text
        await _flutterTts.speak(text.trim());
        
        // Wait and return home
        await Future.delayed(Duration(milliseconds: 1500));
        if (mounted) {
          Navigator.pop(context);
        }
      } else {
        setState(() {
          detectionText = text;
        });
      }
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: GradientBackground(
        colors: [
          Color(0xFF1d4ed8),
          Color(0xFFa855f7),
          Color(0xFF020617),
        ],
        child: SafeArea(
          child: Column(
            children: [
              // Header
              _buildHeader(context),
              
              SizedBox(height: 20),
              
              // Badges
              _buildBadges(),
              
              SizedBox(height: 20),
              
              // Main Card
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Color(0xFF0f172a).withOpacity(0.9),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: Color(0xFF1f2937),
                      ),
                    ),
                    child: Column(
                      children: [
                        // Top Panel - Camera
                        Expanded(
                          flex: 1,
                          child: _buildCameraPanel(size),
                        ),
                        
                        SizedBox(height: 20),
                        
                        // Bottom Panel - Detection Text
                        Expanded(
                          flex: 1,
                          child: _buildTextPanel(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                icon: Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      'OBJECT DETECTION',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Camera → Objects → Auto Voice → Chatbot',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              SizedBox(width: 48), // Balance for back button
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBadges() {
    return Wrap(
      spacing: 10,
      alignment: WrapAlignment.center,
      children: [
        _buildBadge('⚡ FPGA Accelerated'),
        _buildBadge('🎯 YOLO Detection'),
        _buildBadge('🚀 Real-time'),
      ],
    );
  }

  Widget _buildBadge(String text) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildCameraPanel(Size size) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.topLeft,
          colors: [
            Color(0xFF1f2937),
            Color(0xFF020617),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Color(0xFF0ea5e9).withOpacity(0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status Tag
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Color(0xFF0f172a).withOpacity(0.9),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Color(0xFF22c55e)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: Color(0xFF22c55e),
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 6),
                Text(
                  'LIVE CAMERA',
                  style: TextStyle(
                    color: Color(0xFFbbf7d0),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          
          SizedBox(height: 12),
          
          Text(
            'CAMERA VIEW',
            style: TextStyle(
              color: Color(0xFFa5b4fc),
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          
          SizedBox(height: 12),
          
          // Scanning line animation overlay
          Stack(
            children: [
              // Image
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: imageUrl.isNotEmpty
                      ? Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stack) {
                            return Container(
                              color: Colors.black26,
                              child: Center(
                                child: Icon(
                                  Icons.image_not_supported,
                                  color: Colors.white38,
                                  size: 50,
                                ),
                              ),
                            );
                          },
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;
                            return Container(
                              color: Colors.black26,
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: Color(0xFF0ea5e9),
                                ),
                              ),
                            );
                          },
                        )
                      : Container(
                          color: Colors.black26,
                          child: Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFF0ea5e9),
                            ),
                          ),
                        ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTextPanel() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.topLeft,
          colors: [
            Color(0xFF1f2937),
            Color(0xFF020617),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Color(0xFF0ea5e9).withOpacity(0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status Tag
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Color(0xFF0f172a).withOpacity(0.9),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Color(0xFFeab308)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: Color(0xFFeab308),
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 6),
                Text(
                  'Detection + Voice',
                  style: TextStyle(
                    color: Color(0xFFfacc15),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          
          SizedBox(height: 12),
          
          Text(
            'DETECTED OBJECTS',
            style: TextStyle(
              color: Color(0xFFa5b4fc),
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          
          SizedBox(height: 12),
          
          // Text Area
          Expanded(
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Color(0xFF020617),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Color(0xFF4c1d95)),
              ),
              child: SingleChildScrollView(
                child: Text(
                  detectionText.isEmpty ? 'Detecting...' : detectionText,
                  style: TextStyle(
                    color: detectionText.isEmpty
                        ? Colors.white38
                        : Color(0xFFe5e7eb),
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
