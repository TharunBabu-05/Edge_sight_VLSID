import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/speech_service.dart';
import '../../../core/widgets/common_widgets.dart';

class ParentalScreen extends StatefulWidget {
  const ParentalScreen({super.key});

  @override
  State<ParentalScreen> createState() => _ParentalScreenState();
}

class _ParentalScreenState extends State<ParentalScreen> {
  Map<String, dynamic> _summary = {
    'total_seconds': 0,
    'total_minutes': 0,
    'module_breakdown': [],
  };
  List<dynamic> _moduleDetails = [];
  Map<String, dynamic> _mostUsed = {'module': 'None', 'total_seconds': 0};
  Timer? _pollTimer;
  
  // Activity logging
  DateTime? _moduleStartTime;

  @override
  void initState() {
    super.initState();
    _moduleStartTime = DateTime.now();
    _loadAnalytics();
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
      await ApiService.logActivity('parental', startStr, endStr);
    }
  }

  void _greet() {
    Future.delayed(const Duration(milliseconds: 500), () {
      SpeechService.speak(
        'Parental mode opened. Here you can view daily usage statistics and activity details. '
        'Say "today\'s usage" to hear total time, or "most used module" to know which feature was used most.',
      );
    });
  }

  void _startPolling() {
    _pollTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      _loadAnalytics();
    });
  }

  Future<void> _loadAnalytics() async {
    final summary = await ApiService.getAnalyticsDailySummary();
    final details = await ApiService.getAnalyticsModuleDetails();
    final mostUsed = await ApiService.getAnalyticsMostUsed();
    
    if (mounted) {
      setState(() {
        _summary = summary;
        _moduleDetails = details;
        _mostUsed = mostUsed;
      });
    }
  }

  void _speakTodayUsage() {
    final minutes = _summary['total_minutes'] ?? 0;
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    
    String timeText = '';
    if (hours > 0) {
      timeText = '$hours hour${hours > 1 ? 's' : ''} and $mins minute${mins != 1 ? 's' : ''}';
    } else {
      timeText = '$mins minute${mins != 1 ? 's' : ''}';
    }
    
    SpeechService.speak('Today\'s total screen time is $timeText.');
  }

  void _speakMostUsed() {
    final module = _mostUsed['module'] ?? 'None';
    final seconds = _mostUsed['total_seconds'] ?? 0;
    final minutes = seconds ~/ 60;
    
    if (module == 'None' || seconds == 0) {
      SpeechService.speak('No modules have been used today yet.');
    } else {
      SpeechService.speak('The most used module today is $module, with $minutes minutes of usage.');
    }
  }

  String _formatDuration(int seconds) {
    if (seconds < 60) {
      return '$seconds sec';
    } else if (seconds < 3600) {
      final mins = seconds ~/ 60;
      final secs = seconds % 60;
      return secs > 0 ? '${mins}m ${secs}s' : '${mins}m';
    } else {
      final hours = seconds ~/ 3600;
      final mins = (seconds % 3600) ~/ 60;
      return mins > 0 ? '${hours}h ${mins}m' : '${hours}h';
    }
  }

  String _formatTime(String? time) {
    if (time == null || time.isEmpty) return '';
    try {
      final parts = time.split(':');
      if (parts.length >= 2) {
        final hour = int.parse(parts[0]);
        final minute = int.parse(parts[1]);
        final period = hour >= 12 ? 'PM' : 'AM';
        final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
        return '$displayHour:${minute.toString().padLeft(2, '0')} $period';
      }
    } catch (_) {}
    return time;
  }

  @override
  Widget build(BuildContext context) {
    final today = DateFormat('EEEE, MMMM d, yyyy').format(DateTime.now());
    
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
                      _buildSummaryCard(today),
                      const SizedBox(height: 16),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _buildBreakdownCard()),
                          const SizedBox(width: 12),
                          Expanded(child: _buildTimelineCard()),
                        ],
                      ),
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
                  'PARENTAL MODE',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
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
            'Daily usage analytics',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String today) {
    final minutes = _summary['total_minutes'] ?? 0;
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    
    return GradientCard(
      borderColor: AppTheme.info.withOpacity(0.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('📊', style: TextStyle(fontSize: 24)),
              const SizedBox(width: 12),
              Text(
                'TODAY\'S SUMMARY',
                style: TextStyle(
                  color: AppTheme.diaryColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          // Stats Row
          Row(
            children: [
              Expanded(
                child: _buildStatBox(
                  'Total Time',
                  hours > 0 ? '$hours h $mins m' : '$mins min',
                  'Today',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatBox(
                  'Most Used',
                  _mostUsed['module'] ?? 'None',
                  _formatDuration(_mostUsed['total_seconds'] ?? 0),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Date display
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.info.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border(
                left: BorderSide(color: AppTheme.info, width: 3),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.calendar_today, size: 16, color: AppTheme.info),
                const SizedBox(width: 8),
                Text(
                  today,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatBox(String label, String value, String subtext) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.darkBg.withOpacity(0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.info.withOpacity(0.5)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: AppTheme.diaryColor,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtext,
            style: TextStyle(
              color: Colors.white.withOpacity(0.4),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBreakdownCard() {
    final breakdown = _summary['module_breakdown'] as List? ?? [];
    final totalMinutes = _summary['total_minutes'] ?? 0;
    final sessionCount = _moduleDetails.length;
    
    // Module colors for pie chart
    final moduleColors = {
      'object_detection': AppTheme.detectColor,
      'location': const Color(0xFFEC4899),
      'chat': AppTheme.info,
      'ocr': AppTheme.ocrColor,
      'mental': AppTheme.mentalColor,
      'diary': AppTheme.diaryColor,
      'medical': AppTheme.medicalColor,
      'parental': AppTheme.parentalColor,
    };
    
    return GradientCard(
      borderColor: AppTheme.diaryColor.withOpacity(0.3),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('📊', style: TextStyle(fontSize: 18)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'USAGE BREAKDOWN',
                  style: TextStyle(
                    color: AppTheme.diaryColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Stats row
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.darkBg.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '$totalMinutes',
                        style: TextStyle(
                          color: AppTheme.info,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'ACTIVE MINUTES',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.5),
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.darkBg.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '$sessionCount',
                        style: TextStyle(
                          color: AppTheme.diaryColor,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'SESSIONS',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.5),
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Pie Chart
          if (breakdown.isEmpty)
            const EmptyState(
              icon: '📊',
              title: 'No data',
              subtitle: 'Usage will appear here',
            )
          else
            Column(
              children: [
                SizedBox(
                  height: 150,
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 2,
                      centerSpaceRadius: 35,
                      sections: breakdown.map((item) {
                        final module = item['module'] ?? '';
                        final seconds = (item['seconds'] ?? 0) as int;
                        final color = moduleColors[module.toLowerCase()] ?? AppTheme.info;
                        final totalSeconds = breakdown.fold<int>(
                          0, (sum, e) => sum + ((e['seconds'] ?? 0) as int));
                        final percentage = totalSeconds > 0 
                            ? (seconds / totalSeconds * 100) 
                            : 0.0;
                        
                        return PieChartSectionData(
                          value: seconds.toDouble(),
                          color: color,
                          radius: 45,
                          title: percentage >= 10 ? '${percentage.toInt()}%' : '',
                          titleStyle: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Legend
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: breakdown.map((item) {
                    final module = item['module'] ?? '';
                    final color = moduleColors[module.toLowerCase()] ?? AppTheme.info;
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          module,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 10,
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildModuleItem(dynamic item) {
    final module = item['module'] ?? '';
    final seconds = item['seconds'] ?? 0;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.darkBg.withOpacity(0.5),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.info.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              module,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            _formatDuration(seconds),
            style: TextStyle(
              color: AppTheme.info,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineCard() {
    return GradientCard(
      borderColor: AppTheme.parentalColor.withOpacity(0.3),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('⏱️', style: TextStyle(fontSize: 18)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'TIMELINE',
                  style: TextStyle(
                    color: AppTheme.diaryColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          if (_moduleDetails.isEmpty)
            const EmptyState(
              icon: '🕐',
              title: 'No activity',
              subtitle: 'Today\'s timeline',
            )
          else
            ...(_moduleDetails.take(5)).map((item) => _buildTimelineItem(item)).toList(),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(dynamic item) {
    final module = item['module'] ?? '';
    final startTime = item['start_time'] ?? '';
    final duration = item['duration_seconds'] ?? 0;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _formatTime(startTime),
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(top: 3),
            decoration: BoxDecoration(
              color: AppTheme.diaryColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  module,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  _formatDuration(duration),
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.4),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlsCard() {
    return Row(
      children: [
        Expanded(
          child: GradientButton(
            text: "Today's Usage",
            icon: Icons.timer,
            gradient: AppTheme.primaryGradient,
            onPressed: _speakTodayUsage,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: GradientButton(
            text: "Most Used",
            icon: Icons.star,
            gradient: AppTheme.diaryGradient,
            onPressed: _speakMostUsed,
          ),
        ),
      ],
    );
  }
}
