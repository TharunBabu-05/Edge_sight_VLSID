import 'dart:async';
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/speech_service.dart';
import '../../../core/widgets/common_widgets.dart';

class OcrScreen extends StatefulWidget {
  const OcrScreen({super.key});

  @override
  State<OcrScreen> createState() => _OcrScreenState();
}

class _OcrScreenState extends State<OcrScreen> {
  bool _isCapturing = false;
  String _ocrText = '';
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
      await ApiService.logActivity('ocr', startStr, endStr);
    }
  }

  void _greet() {
    Future.delayed(const Duration(milliseconds: 500), () {
      SpeechService.speak(
        'OCR Scanner opened. Tap the capture button to scan text from the camera. '
        'The detected text will be displayed and read aloud.',
      );
    });
  }

  Future<void> _captureAndScan() async {
    setState(() {
      _isCapturing = true;
      _ocrText = '';
      _hasResult = false;
    });
    
    SpeechService.speak('Capturing image...');
    
    final result = await ApiService.ocrCapture();
    
    if (result == 'OK') {
      // Get the OCR text
      final text = await ApiService.getOcrText();
      
      setState(() {
        _isCapturing = false;
        _ocrText = text;
        _imageUrl = '${ApiService.getOcrResultImageUrl()}?t=${DateTime.now().millisecondsSinceEpoch}';
        _hasResult = true;
      });
      
      if (text.isNotEmpty) {
        SpeechService.speak(
          'Text detected: $text',
          onComplete: _autoRedirect && mounted ? () {
            Navigator.pop(context);
          } : null,
        );
      } else {
        SpeechService.speak(
          'No text detected in the image.',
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

  void _speakText() {
    if (_ocrText.isNotEmpty) {
      SpeechService.speak(_ocrText);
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
                  'OCR SCANNER',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 3,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 48),
            ],
          ),
          Text(
            'Text recognition from camera',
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
      borderColor: AppTheme.ocrColor.withOpacity(0.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('📷', style: TextStyle(fontSize: 24)),
              const SizedBox(width: 12),
              Text(
                'CAMERA PREVIEW',
                style: TextStyle(
                  color: AppTheme.ocrColor,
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
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppTheme.darkBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.ocrColor.withOpacity(0.3)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: _isCapturing
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const CircularProgressIndicator(color: AppTheme.ocrColor),
                          const SizedBox(height: 16),
                          Text(
                            'Capturing & Processing...',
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
                                color: AppTheme.ocrColor,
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
            text: _isCapturing ? 'Scanning...' : 'Capture & Scan',
            icon: _isCapturing ? null : Icons.document_scanner,
            gradient: const LinearGradient(
              colors: [AppTheme.ocrColor, Color(0xFF059669)],
            ),
            isLoading: _isCapturing,
            onPressed: _isCapturing ? null : _captureAndScan,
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
            '📝',
            style: TextStyle(
              fontSize: 48,
              color: Colors.white.withOpacity(0.3),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap capture to scan',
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
                color: AppTheme.ocrColor,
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
    return GradientCard(
      borderColor: AppTheme.ocrColor.withOpacity(0.3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Text('📄', style: TextStyle(fontSize: 20)),
                  const SizedBox(width: 12),
                  Text(
                    'DETECTED TEXT',
                    style: TextStyle(
                      color: AppTheme.ocrColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
              if (_ocrText.isNotEmpty)
                Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.volume_up, color: AppTheme.ocrColor, size: 20),
                      onPressed: _speakText,
                      tooltip: 'Read text',
                    ),
                    IconButton(
                      icon: const Icon(Icons.stop, color: AppTheme.warning, size: 20),
                      onPressed: _stopSpeaking,
                      tooltip: 'Stop',
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 16),
          
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 100),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.darkBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.ocrColor.withOpacity(0.3)),
            ),
            child: _ocrText.isEmpty
                ? Center(
                    child: Text(
                      _hasResult ? 'No text detected' : 'Text will appear here',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.4),
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  )
                : SelectableText(
                    _ocrText,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      height: 1.6,
                    ),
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
                  ? AppTheme.ocrColor.withOpacity(0.5) 
                  : Colors.white.withOpacity(0.1),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Auto-return after reading',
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
                activeColor: AppTheme.ocrColor,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: GradientButton(
                text: 'Read Text',
                icon: Icons.volume_up,
                gradient: AppTheme.primaryGradient,
                isEnabled: _ocrText.isNotEmpty,
                onPressed: _ocrText.isNotEmpty ? _speakText : null,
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
