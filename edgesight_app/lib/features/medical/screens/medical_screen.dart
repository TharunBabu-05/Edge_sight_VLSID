import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/speech_service.dart';
import '../../../core/services/gemini_service.dart';
import '../../../core/widgets/common_widgets.dart';

class MedicalScreen extends StatefulWidget {
  const MedicalScreen({super.key});

  @override
  State<MedicalScreen> createState() => _MedicalScreenState();
}

class _MedicalScreenState extends State<MedicalScreen> {
  bool _isRecording = false;
  bool _isLoading = false;
  List<dynamic> _notes = [];
  Timer? _pollTimer;
  String _currentTranscript = '';
  String _lastTips = '';
  
  // Activity logging
  DateTime? _moduleStartTime;

  @override
  void initState() {
    super.initState();
    _moduleStartTime = DateTime.now();
    _loadNotes();
    _startPolling();
    _greet();
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _logActivity();
    super.dispose();
  }

  Future<void> _logActivity() async {
    if (_moduleStartTime != null) {
      final startStr = _moduleStartTime!.toIso8601String();
      final endStr = DateTime.now().toIso8601String();
      await ApiService.logActivity('medical', startStr, endStr);
    }
  }

  void _greet() {
    Future.delayed(const Duration(milliseconds: 500), () {
      SpeechService.speak(
        'Medical Assistance opened. Describe your health concern and I will provide '
        'general wellness tips. Remember, this is not a replacement for professional medical advice.',
      );
    });
  }

  void _startPolling() {
    _pollTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      _loadNotes();
    });
  }

  Future<void> _loadNotes() async {
    final notes = await ApiService.getMedicalList();
    if (mounted) {
      setState(() => _notes = notes);
    }
  }

  Future<void> _startRecording() async {
    setState(() {
      _isRecording = true;
      _currentTranscript = '';
    });

    await SpeechService.startListening(
      onResult: (text) {
        setState(() => _currentTranscript = text);
      },
      onDone: () async {
        setState(() {
          _isRecording = false;
          _isLoading = true;
        });
        
        if (_currentTranscript.isNotEmpty) {
          // Check for commands
          final lower = _currentTranscript.toLowerCase();
          if (lower.contains('read last')) {
            _readLast();
          } else if (lower.contains('exit') || lower.contains('go back')) {
            Navigator.pop(context);
          } else {
            // Generate medical tips using Gemini
            final tips = await GeminiService.generateMedicalTips(_currentTranscript);
            setState(() {
              _lastTips = tips;
              _isLoading = false;
            });
            SpeechService.speak(tips);
            _loadNotes();
          }
        } else {
          setState(() => _isLoading = false);
        }
      },
    );
  }

  Future<void> _stopRecording() async {
    await SpeechService.stopListening();
    setState(() => _isRecording = false);
  }

  Future<void> _readLast() async {
    setState(() => _isLoading = true);
    final text = await ApiService.getMedicalReadLast();
    setState(() => _isLoading = false);
    SpeechService.speak(text);
  }

  void _readNote(String health, String tips) {
    SpeechService.speak('Your health concern was: $health. Suggestions: $tips');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                      _buildControlPanel(),
                      const SizedBox(height: 16),
                      _buildNotesPanel(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: const VoiceStopButton(),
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
                  'MEDICAL ASSISTANCE',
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
            'AI-powered health tips',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlPanel() {
    return GradientCard(
      borderColor: AppTheme.medicalColor.withOpacity(0.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🏥', style: TextStyle(fontSize: 24)),
              const SizedBox(width: 12),
              Text(
                'HEALTH CHECK',
                style: TextStyle(
                  color: AppTheme.medicalColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Disclaimer
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.error.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border(
                left: BorderSide(color: AppTheme.error, width: 3),
              ),
            ),
            child: Text(
              '⚠️ This is not a medical diagnosis. Please consult a qualified doctor for professional medical advice.',
              style: TextStyle(
                color: AppTheme.error.withAlpha(200),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Status Section
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.darkBg.withOpacity(0.5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.medicalColor.withOpacity(0.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Describe your health concern and I will provide general wellness tips and suggestions.',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 12),
                StatusIndicator(
                  text: 'Ready to Help',
                  isActive: true,
                  activeColor: AppTheme.success,
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Recording indicator
          if (_isRecording)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                children: [
                  RecordingIndicator(
                    text: 'Listening to your health concern...',
                    isRecording: true,
                  ),
                  if (_currentTranscript.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.darkBg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppTheme.medicalColor.withOpacity(0.3)),
                      ),
                      child: Text(
                        _currentTranscript,
                        style: const TextStyle(color: Colors.white, fontSize: 14),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          
          // Last tips display
          if (_lastTips.isNotEmpty && !_isRecording)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.medicalColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.medicalColor.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '💡 AI Suggestions',
                    style: TextStyle(
                      color: AppTheme.medicalColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _lastTips,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          
          // Control Buttons
          Column(
            children: [
              GradientButton(
                text: _isRecording ? 'Stop Recording' : 'Describe Health Concern',
                icon: _isRecording ? Icons.stop : Icons.mic,
                gradient: _isRecording ? AppTheme.dangerGradient : AppTheme.medicalGradient,
                isLoading: _isLoading,
                onPressed: _isRecording ? _stopRecording : _startRecording,
              ),
              const SizedBox(height: 10),
              GradientButton(
                text: "Read Last Advice",
                icon: Icons.history,
                gradient: AppTheme.primaryGradient,
                height: 48,
                isEnabled: !_isRecording && !_isLoading,
                onPressed: _readLast,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNotesPanel() {
    return GradientCard(
      borderColor: AppTheme.medicalColor.withOpacity(0.3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('📋', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 12),
              Text(
                'HEALTH NOTES',
                style: TextStyle(
                  color: AppTheme.medicalColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          if (_notes.isEmpty)
            const EmptyState(
              icon: '🩺',
              title: 'No health notes yet',
              subtitle: 'Describe your concern to get wellness tips!',
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _notes.length,
              itemBuilder: (context, index) {
                final note = _notes[index];
                return _buildNoteItem(note);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildNoteItem(dynamic note) {
    final date = note['date'] ?? '';
    final time = note['time'] ?? '';
    final health = note['health'] ?? '';
    final tips = note['tips'] ?? '';

    String formattedDate = date;
    try {
      final parsedDate = DateTime.parse(date);
      formattedDate = DateFormat('MMMM d, yyyy').format(parsedDate);
    } catch (_) {}

    return GestureDetector(
      onTap: () => _readNote(health, tips),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.darkBg.withOpacity(0.5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.medicalColor.withOpacity(0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  formattedDate,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  time,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.4),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              health,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                height: 1.5,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Text(
              tips,
              style: TextStyle(
                color: AppTheme.info,
                fontSize: 12,
                fontStyle: FontStyle.italic,
                height: 1.4,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
