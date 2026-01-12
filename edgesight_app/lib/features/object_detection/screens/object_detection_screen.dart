import 'dart:async';
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/speech_service.dart';
import '../../../core/widgets/common_widgets.dart';

class ObjectDetectionScreen extends StatefulWidget {
  const ObjectDetectionScreen({super.key});

  @override
  State<ObjectDetectionScreen> createState() => _ObjectDetectionScreenState();
}

class _ObjectDetectionScreenState extends State<ObjectDetectionScreen> {
  bool _isCapturing = false;
  String _detectionText = '';
  String? _imageUrl;
  bool _hasResult = false;
  bool _autoRedirect = false; // Toggle for auto-redirect after TTS
  
  // Activity logging
  DateTime? _moduleStartTime;

  @override
  void initState() {
    super.initState();
    _moduleStartTime = DateTime.now();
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
      await ApiService.logActivity('detect', startStr, endStr);
    }
  }

  void _greet() {
    Future.delayed(const Duration(milliseconds: 500), () {
      SpeechService.speak(
        'Object Detection opened. Tap the detect button to capture an image and identify objects. '
        'Detected objects will be announced.',
      );
    });
  }

  Future<void> _captureAndDetect() async {
    setState(() {
      _isCapturing = true;
      _detectionText = '';
      _hasResult = false;
    });
    
    SpeechService.speak('Analyzing scene...');
    
    final result = await ApiService.detectCapture();
    
    if (result == 'OK') {
      // Get the detection text
      final text = await ApiService.getDetectText();
      
      setState(() {
        _isCapturing = false;
        _detectionText = text;
        _imageUrl = '${ApiService.getDetectResultImageUrl()}?t=${DateTime.now().millisecondsSinceEpoch}';
        _hasResult = true;
      });
      
      if (text.isNotEmpty && text != 'No object detected') {
        SpeechService.speak(
          'Detected: $text',
          onComplete: _autoRedirect && mounted ? () {
            Navigator.pop(context);
          } : null,
        );
      } else {
        SpeechService.speak(
          'No objects detected in the scene.',
          onComplete: _autoRedirect && mounted ? () {
            Navigator.pop(context);
          } : null,
        );
      }
    } else {
      setState(() {
        _isCapturing = false;
      });
      SpeechService.speak('Failed to capture image. Please try again.');
    }
  }

  void _speakDetections() {
    if (_detectionText.isNotEmpty) {
      SpeechService.speak('Detected objects: $_detectionText');
    }
  }

  void _stopSpeaking() {
    SpeechService.stop();
  }

  List<Map<String, dynamic>> _parseDetections() {
    if (_detectionText.isEmpty || _detectionText == 'No object detected') {
      return [];
    }
    
    final items = _detectionText.split(', ');
    return items.map((item) {
      final parts = item.split(' ');
      if (parts.length >= 2) {
        final count = int.tryParse(parts[0]) ?? 1;
        final name = parts.sublist(1).join(' ');
        return {'count': count, 'name': name};
      }
      return {'count': 1, 'name': item};
    }).toList();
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
                      _buildPreviewCard(),
                      const SizedBox(height: 16),
                      _buildResultCard(),
                      const SizedBox(height: 16),
                      _buildControlsCard(),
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
              const Expanded(
                child: Text(
                  'OBJECT DETECTION',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 48),
            ],
          ),
          Text(
            'FPGA-powered YOLO detection',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewCard() {
    return GradientCard(
      borderColor: AppTheme.detectColor.withOpacity(0.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🎯', style: TextStyle(fontSize: 24)),
              const SizedBox(width: 12),
              Text(
                'CAMERA VIEW',
                style: TextStyle(
                  color: AppTheme.detectColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Image Preview - shows live feed or result
          Container(
            height: 220,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppTheme.darkBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.detectColor.withOpacity(0.3)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: _isCapturing
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const CircularProgressIndicator(color: AppTheme.detectColor),
                          const SizedBox(height: 16),
                          Text(
                            'Running YOLO inference...',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.6),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    )
                  : _imageUrl != null
                      ? Image.network(
                          _imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _buildPlaceholder(),
                          loadingBuilder: (_, child, progress) {
                            if (progress == null) return child;
                            return Center(
                              child: CircularProgressIndicator(
                                color: AppTheme.detectColor,
                                value: progress.expectedTotalBytes != null
                                    ? progress.cumulativeBytesLoaded / progress.expectedTotalBytes!
                                    : null,
                              ),
                            );
                          },
                        )
                      : _buildLiveCameraPreview(),
            ),
          ),
          
          const SizedBox(height: 16),
          
          GradientButton(
            text: _isCapturing ? 'Detecting...' : 'Detect Objects',
            icon: _isCapturing ? null : Icons.search,
            gradient: const LinearGradient(
              colors: [AppTheme.detectColor, Color(0xFFEA580C)],
            ),
            isLoading: _isCapturing,
            onPressed: _isCapturing ? null : _captureAndDetect,
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '🔍',
            style: TextStyle(
              fontSize: 48,
              color: Colors.white.withOpacity(0.3),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap to detect objects',
            style: TextStyle(
              color: Colors.white.withOpacity(0.4),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  /// Live camera preview from the board
  Widget _buildLiveCameraPreview() {
    // Use a key with timestamp to force refresh the image periodically
    final cameraUrl = '${ApiService.getLiveCameraUrl()}?t=${DateTime.now().millisecondsSinceEpoch ~/ 500}';
    
    return Stack(
      children: [
        Image.network(
          cameraUrl,
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
          errorBuilder: (_, __, ___) => _buildPlaceholder(),
          loadingBuilder: (_, child, progress) {
            if (progress == null) return child;
            return Center(
              child: CircularProgressIndicator(
                color: AppTheme.detectColor,
              ),
            );
          },
        ),
        // Live indicator
        Positioned(
          top: 8,
          right: 8,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.red,
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.circle, color: Colors.white, size: 8),
                SizedBox(width: 4),
                Text(
                  'LIVE',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResultCard() {
    final detections = _parseDetections();
    
    return GradientCard(
      borderColor: AppTheme.detectColor.withOpacity(0.3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Text('📋', style: TextStyle(fontSize: 20)),
                  const SizedBox(width: 12),
                  Text(
                    'DETECTED OBJECTS',
                    style: TextStyle(
                      color: AppTheme.detectColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
              if (_detectionText.isNotEmpty)
                IconButton(
                  icon: Icon(Icons.volume_up, color: AppTheme.detectColor, size: 20),
                  onPressed: _speakDetections,
                  tooltip: 'Read detections',
                ),
            ],
          ),
          const SizedBox(height: 16),
          
          if (!_hasResult)
            const EmptyState(
              icon: '🎯',
              title: 'No detections yet',
              subtitle: 'Capture an image to detect objects',
            )
          else if (detections.isEmpty)
            const EmptyState(
              icon: '❌',
              title: 'No objects detected',
              subtitle: 'Try capturing a different scene',
            )
          else
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: detections.map((item) => _buildDetectionChip(item)).toList(),
            ),
          
          if (_detectionText.isNotEmpty && _detectionText != 'No object detected') ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.detectColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border(
                  left: BorderSide(color: AppTheme.detectColor, width: 3),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, size: 16, color: AppTheme.detectColor),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _detectionText,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 13,
                      ),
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

  Widget _buildDetectionChip(Map<String, dynamic> item) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.detectColor.withOpacity(0.2),
            AppTheme.detectColor.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppTheme.detectColor.withOpacity(0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppTheme.detectColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '${item['count']}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            item['name'],
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlsCard() {
    return Column(
      children: [
        // Auto-redirect toggle
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: AppTheme.darkBg.withOpacity(0.5),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _autoRedirect 
                  ? AppTheme.detectColor.withOpacity(0.5) 
                  : Colors.white.withOpacity(0.1),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Auto-return after detection',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 14,
                ),
              ),
              Switch(
                value: _autoRedirect,
                onChanged: (value) {
                  setState(() => _autoRedirect = value);
                  SpeechService.speak(
                    value ? 'Auto return enabled' : 'Auto return disabled',
                  );
                },
                activeColor: AppTheme.detectColor,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: GradientButton(
                text: 'Announce',
                icon: Icons.volume_up,
                gradient: AppTheme.primaryGradient,
                isEnabled: _detectionText.isNotEmpty,
                onPressed: _detectionText.isNotEmpty ? _speakDetections : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: GradientButton(
                text: 'Stop Voice',
                icon: Icons.stop,
                gradient: AppTheme.dangerGradient,
                onPressed: _stopSpeaking,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
