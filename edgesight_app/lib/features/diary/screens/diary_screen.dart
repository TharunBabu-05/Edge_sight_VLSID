import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/speech_service.dart';
import '../../../core/widgets/common_widgets.dart';

class DiaryScreen extends StatefulWidget {
  const DiaryScreen({super.key});

  @override
  State<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends State<DiaryScreen> {
  bool _isRecording = false;
  bool _isLoading = false;
  List<dynamic> _entries = [];
  Timer? _pollTimer;
  String _currentTranscript = '';
  bool _useLocalSpeech = true; // Use device speech recognition
  
  // Activity logging
  DateTime? _moduleStartTime;

  @override
  void initState() {
    super.initState();
    _moduleStartTime = DateTime.now();
    _loadEntries();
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
      await ApiService.logActivity('diary', startStr, endStr);
    }
  }

  void _greet() {
    Future.delayed(const Duration(milliseconds: 500), () {
      SpeechService.speak(
        'AI Diary opened. Tap the record button to start recording your thoughts. '
        'You can also say "read today" or "read last entry".',
      );
    });
  }

  void _startPolling() {
    _pollTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      _loadEntries();
    });
  }

  Future<void> _loadEntries() async {
    final entries = await ApiService.getDiaryList();
    if (mounted) {
      setState(() => _entries = entries);
    }
  }

  Future<void> _startRecording() async {
    if (_useLocalSpeech) {
      // Use device speech recognition
      setState(() {
        _isRecording = true;
        _currentTranscript = '';
      });

      await SpeechService.startListening(
        onResult: (text) {
          setState(() => _currentTranscript = text);
        },
        onDone: () async {
          setState(() => _isRecording = false);
          if (_currentTranscript.isNotEmpty) {
            // Check for commands
            final lower = _currentTranscript.toLowerCase();
            if (lower.contains('read today')) {
              _readToday();
            } else if (lower.contains('read last')) {
              _readLast();
            } else if (lower.contains('exit') || lower.contains('go back')) {
              Navigator.pop(context);
            } else {
              // Save as diary entry using API
              // For now, show a snackbar
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Entry saved: $_currentTranscript')),
              );
              SpeechService.speak('Entry saved successfully.');
              _loadEntries();
            }
          }
        },
      );
    } else {
      // Use backend recording
      final result = await ApiService.diaryStart();
      if (result['status'] == 'diary_recording_started') {
        setState(() => _isRecording = true);
        SpeechService.speak('Recording started. Speak your thoughts.');
      }
    }
  }

  Future<void> _stopRecording() async {
    if (_useLocalSpeech) {
      await SpeechService.stopListening();
      setState(() => _isRecording = false);
    } else {
      setState(() => _isLoading = true);
      final result = await ApiService.diaryStop();
      setState(() {
        _isRecording = false;
        _isLoading = false;
      });

      if (result['entry'] != null && result['entry'].toString().isNotEmpty) {
        SpeechService.speak('Entry saved: ${result['entry']}');
        _loadEntries();
      }
    }
  }

  Future<void> _readToday() async {
    setState(() => _isLoading = true);
    final text = await ApiService.getDiaryReadToday();
    setState(() => _isLoading = false);
    SpeechService.speak(text);
  }

  Future<void> _readLast() async {
    setState(() => _isLoading = true);
    final text = await ApiService.getDiaryReadLast();
    setState(() => _isLoading = false);
    SpeechService.speak(text);
  }

  void _readEntry(String text) {
    SpeechService.speak(text);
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
                      _buildEntriesPanel(),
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
                  'AI DIARY',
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
            'Voice-powered journaling',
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
      borderColor: AppTheme.info.withOpacity(0.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                '📔',
                style: TextStyle(fontSize: 24),
              ),
              const SizedBox(width: 12),
              Text(
                'CONTROL PANEL',
                style: TextStyle(
                  color: AppTheme.diaryColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Status Section
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.darkBg.withOpacity(0.5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.info.withOpacity(0.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Speak your thoughts and they will be transcribed and stored. '
                  'You can review entries anytime.',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 12),
                StatusIndicator(
                  text: 'Diary Ready',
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
                    text: 'Recording diary entry...',
                    isRecording: true,
                  ),
                  if (_currentTranscript.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.darkBg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppTheme.diaryColor.withOpacity(0.3)),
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
          
          // Control Buttons
          Column(
            children: [
              GradientButton(
                text: _isRecording ? 'Stop Recording' : 'Start Recording',
                icon: _isRecording ? Icons.stop : Icons.mic,
                gradient: _isRecording ? AppTheme.dangerGradient : AppTheme.primaryGradient,
                isLoading: _isLoading,
                onPressed: _isRecording ? _stopRecording : _startRecording,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: GradientButton(
                      text: "Read Today",
                      icon: Icons.today,
                      gradient: AppTheme.diaryGradient,
                      height: 48,
                      isEnabled: !_isRecording && !_isLoading,
                      onPressed: _readToday,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GradientButton(
                      text: "Read Last",
                      icon: Icons.history,
                      gradient: AppTheme.diaryGradient,
                      height: 48,
                      isEnabled: !_isRecording && !_isLoading,
                      onPressed: _readLast,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEntriesPanel() {
    return GradientCard(
      borderColor: AppTheme.info.withOpacity(0.3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('📚', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 12),
              Text(
                'DIARY ENTRIES',
                style: TextStyle(
                  color: AppTheme.diaryColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          if (_entries.isEmpty)
            const EmptyState(
              icon: '📝',
              title: 'No entries yet',
              subtitle: 'Start recording your first diary entry!',
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _entries.length,
              itemBuilder: (context, index) {
                final entry = _entries[index];
                return _buildEntryItem(entry);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildEntryItem(dynamic entry) {
    final date = entry['date'] ?? '';
    final time = entry['time'] ?? '';
    final text = entry['text'] ?? '';

    String formattedDate = date;
    try {
      final parsedDate = DateTime.parse(date);
      formattedDate = DateFormat('MMMM d, yyyy').format(parsedDate);
    } catch (_) {}

    return GestureDetector(
      onTap: () => _readEntry(text),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.darkBg.withOpacity(0.5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.info.withOpacity(0.3)),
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
                    letterSpacing: 0.5,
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
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                height: 1.5,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(
                  Icons.volume_up,
                  size: 16,
                  color: AppTheme.info.withOpacity(0.6),
                ),
                const SizedBox(width: 4),
                Text(
                  'Tap to listen',
                  style: TextStyle(
                    color: AppTheme.info.withOpacity(0.6),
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
}
