import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/speech_service.dart';
import '../../../core/widgets/common_widgets.dart';

class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  bool _isLoading = false;
  bool _isRecordingVoice = false;
  bool _isNavigating = false;
  
  // Location data
  double _latitude = 0.0;
  double _longitude = 0.0;
  double _accuracy = 0.0;
  double _altitude = 0.0;
  double _speed = 0.0;
  String _lastUpdate = 'Never';
  int _updateCount = 0;
  
  // Navigation data
  String _destination = '';
  String _routeInstructions = '';
  String _distance = '--';
  String _duration = '--';
  List<dynamic> _places = [];
  bool _showPlaces = false;
  
  StreamSubscription<Position>? _positionStream;
  DateTime? _moduleStartTime;

  @override
  void initState() {
    super.initState();
    _moduleStartTime = DateTime.now();
    _initializeLocation();
    _greet();
  }

  @override
  void dispose() {
    _positionStream?.cancel();
    _voiceRecordingTimer?.cancel();
    _countdownTimer?.cancel();
    _logActivity();
    super.dispose();
  }

  void _greet() {
    Future.delayed(const Duration(milliseconds: 500), () {
      SpeechService.speak(
        'Location Tracker opened. Your current location will be displayed. '
        'Tap the microphone button to give voice commands like "navigate to" or "find hotels near me".',
      );
    });
  }

  Future<void> _logActivity() async {
    if (_moduleStartTime != null) {
      final startTime = _moduleStartTime!.toIso8601String().split('T')[1].split('.')[0];
      final endTime = DateTime.now().toIso8601String().split('T')[1].split('.')[0];
      await ApiService.logActivity('location', startTime, endTime);
    }
  }

  Future<void> _initializeLocation() async {
    setState(() => _isLoading = true);
    
    // Check permissions
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() => _isLoading = false);
      _showError('Location services are disabled. Please enable them.');
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() => _isLoading = false);
        _showError('Location permissions are denied.');
        return;
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      setState(() => _isLoading = false);
      _showError('Location permissions are permanently denied.');
      return;
    }

    // Get current position
    await _getCurrentPosition();
    
    // Start listening to position updates
    _startLocationStream();
    
    setState(() => _isLoading = false);
  }

  Future<void> _getCurrentPosition() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      _updatePosition(position);
    } catch (e) {
      _showError('Error getting location: $e');
    }
  }

  void _startLocationStream() {
    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10, // Update every 10 meters
    );

    _positionStream = Geolocator.getPositionStream(
      locationSettings: locationSettings,
    ).listen((Position position) {
      _updatePosition(position);
    });
  }

  void _updatePosition(Position position) {
    setState(() {
      _latitude = position.latitude;
      _longitude = position.longitude;
      _accuracy = position.accuracy;
      _altitude = position.altitude;
      _speed = position.speed * 3.6; // m/s to km/h
      _updateCount++;
      _lastUpdate = '${DateTime.now().hour.toString().padLeft(2, '0')}:'
          '${DateTime.now().minute.toString().padLeft(2, '0')}:'
          '${DateTime.now().second.toString().padLeft(2, '0')}';
    });
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.error,
      ),
    );
  }

  Future<void> _refreshLocation() async {
    SpeechService.speak('Refreshing location.');
    setState(() => _isLoading = true);
    await _getCurrentPosition();
    setState(() => _isLoading = false);
  }

  Future<void> _openInMaps() async {
    final url = 'https://www.google.com/maps/search/?api=1&query=$_latitude,$_longitude';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    }
  }

  Timer? _voiceRecordingTimer;
  int _recordingCountdown = 5;
  Timer? _countdownTimer;

  Future<void> _startVoiceNavigation() async {
    if (_isRecordingVoice) {
      await _stopVoiceRecording();
      return;
    }

    setState(() {
      _isRecordingVoice = true;
      _destination = 'Listening...';
      _routeInstructions = '';
      _places = [];
      _showPlaces = false;
      _recordingCountdown = 5;
    });

    // Start recording on the BOARD's microphone via API
    try {
      final startResult = await ApiService.startNavRecording();
      
      if (startResult['status'] == 'recording_started') {
        SpeechService.speak('Recording started. Say your destination.');
        
        // Start countdown display
        _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
          setState(() {
            _recordingCountdown--;
            _destination = 'Recording... $_recordingCountdown s';
          });
        });
        
        // Auto-stop after 5 seconds like the HTML version
        _voiceRecordingTimer = Timer(const Duration(seconds: 5), () async {
          if (_isRecordingVoice) {
            await _stopVoiceRecording();
          }
        });
      } else {
        setState(() => _isRecordingVoice = false);
        SpeechService.speak('Failed to start recording on board.');
        _showError('Failed to start recording: ${startResult['status'] ?? startResult['error']}');
      }
    } catch (e) {
      setState(() => _isRecordingVoice = false);
      SpeechService.speak('Error connecting to board microphone.');
      _showError('Error: $e');
    }
  }

  Future<void> _stopVoiceRecording() async {
    _voiceRecordingTimer?.cancel();
    _countdownTimer?.cancel();
    
    if (!_isRecordingVoice) return;
    
    setState(() {
      _isRecordingVoice = false;
      _destination = 'Processing...';
    });

    // Stop recording on the BOARD and get transcribed text + navigation
    try {
      final result = await ApiService.stopNavRecording(_latitude, _longitude);
      
      if (result['success'] == true) {
        final transcript = result['transcript'] ?? '';
        setState(() => _destination = transcript);
        
        if (result['is_places_query'] == true) {
          // Handle places search result
          setState(() {
            _places = result['places'] ?? [];
            _showPlaces = true;
            _isNavigating = false;
          });

          final count = _places.length;
          SpeechService.speak('Found $count places nearby. Tap on any place to navigate.');
        } else if (transcript.isNotEmpty) {
          // Handle navigation result
          setState(() {
            _routeInstructions = result['route'] ?? '';
            _distance = result['distance'] ?? '--';
            _duration = result['duration'] ?? '--';
            _isNavigating = false;
          });

          // Speak navigation instructions
          final instructions = result['route'] ?? 'Route found';
          SpeechService.speak(
            'Navigation to $transcript. Distance is $_distance. '
            'Estimated time is $_duration. $instructions',
          );
        } else {
          SpeechService.speak('No destination heard. Please try again.');
          setState(() => _destination = '');
        }
      } else {
        SpeechService.speak('Navigation failed. ${result['error'] ?? ''}');
        _showError('Navigation failed: ${result['error'] ?? 'Unknown error'}');
        setState(() => _destination = '');
      }
    } catch (e) {
      SpeechService.speak('Error processing voice command.');
      _showError('Error: $e');
      setState(() => _destination = '');
    }
  }

  // Keep this method for manual text input navigation
  Future<void> _processVoiceCommand(String command) async {
    setState(() => _isNavigating = true);

    SpeechService.speak('Processing your request for: $command');

    try {
      final result = await ApiService.processNavigation(
        _latitude,
        _longitude,
        command,
      );

      if (result['success'] == true) {
        if (result['is_places_query'] == true) {
          // Handle places search result
          setState(() {
            _places = result['places'] ?? [];
            _showPlaces = true;
            _isNavigating = false;
          });

          final count = _places.length;
          SpeechService.speak('Found $count places nearby. Tap on any place to navigate.');
        } else {
          // Handle navigation result
          setState(() {
            _routeInstructions = result['route'] ?? '';
            _distance = result['distance'] ?? '--';
            _duration = result['duration'] ?? '--';
            _showPlaces = false;
            _isNavigating = false;
          });

          _speakNavigationInstructions();
        }
      } else {
        setState(() => _isNavigating = false);
        final error = result['error'] ?? 'Unknown error';
        SpeechService.speak('Sorry, I could not process your request. $error');
      }
    } catch (e) {
      setState(() => _isNavigating = false);
      SpeechService.speak('Error processing navigation request.');
    }
  }

  void _speakNavigationInstructions() {
    if (_routeInstructions.isNotEmpty) {
      // Speak a summary
      SpeechService.speak(
        'Route to $_destination found. Distance: $_distance. Duration: $_duration. '
        'Check the instructions below for step by step directions.',
      );
    }
  }

  void _navigateToPlace(Map<String, dynamic> place) {
    final name = place['name'] ?? 'destination';
    final lat = place['lat'];
    final lng = place['lng'];
    
    // Open in Google Maps
    final url = 'https://www.google.com/maps/dir/?api=1&origin=$_latitude,$_longitude&destination=$lat,$lng';
    launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    
    SpeechService.speak('Opening navigation to $name in Google Maps.');
  }

  void _stopSpeaking() {
    SpeechService.stop();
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
                      _buildLocationCard(),
                      const SizedBox(height: 16),
                      _buildControlsCard(),
                      const SizedBox(height: 16),
                      if (_isRecordingVoice || _destination.isNotEmpty)
                        _buildVoiceCard(),
                      if (_routeInstructions.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        _buildNavigationCard(),
                      ],
                      if (_showPlaces && _places.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        _buildPlacesCard(),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: _buildVoiceFAB(),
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
              Expanded(
                child: ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [Color(0xFF8B5CF6), Color(0xFFD946EF)],
                  ).createShader(bounds),
                  child: const Text(
                    'LOCATION TRACKER',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 48),
            ],
          ),
          Text(
            'GPS & Voice Navigation',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationCard() {
    return GradientCard(
      borderColor: const Color(0xFF8B5CF6).withOpacity(0.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Text('📍', style: TextStyle(fontSize: 24)),
                  const SizedBox(width: 12),
                  Text(
                    'CURRENT LOCATION',
                    style: TextStyle(
                      color: const Color(0xFF8B5CF6),
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
              StatusIndicator(
                text: 'Update #$_updateCount',
                isActive: true,
                activeColor: AppTheme.success,
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Location Info Grid
          _buildInfoRow('Latitude', _latitude.toStringAsFixed(6)),
          _buildInfoRow('Longitude', _longitude.toStringAsFixed(6)),
          _buildInfoRow('Accuracy', '±${_accuracy.toStringAsFixed(1)} m'),
          _buildInfoRow('Altitude', '${_altitude.toStringAsFixed(1)} m'),
          _buildInfoRow('Speed', '${_speed.toStringAsFixed(1)} km/h'),
          _buildInfoRow('Last Update', _lastUpdate),

          const SizedBox(height: 16),

          // Quick Actions
          Row(
            children: [
              Expanded(
                child: GradientButton(
                  text: 'Refresh',
                  icon: Icons.refresh,
                  gradient: AppTheme.primaryGradient,
                  height: 44,
                  isLoading: _isLoading,
                  onPressed: _refreshLocation,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GradientButton(
                  text: 'Open Map',
                  icon: Icons.map,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF8B5CF6), Color(0xFFD946EF)],
                  ),
                  height: 44,
                  onPressed: _openInMaps,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlsCard() {
    return GradientCard(
      borderColor: AppTheme.info.withOpacity(0.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🎤', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 12),
              Text(
                'VOICE NAVIGATION',
                style: TextStyle(
                  color: AppTheme.info,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Use voice commands to navigate or find places:\n'
            '• "Navigate to [destination]"\n'
            '• "Find hotels near me"\n'
            '• "Restaurants nearby"',
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVoiceCard() {
    return GradientCard(
      borderColor: _isRecordingVoice
          ? AppTheme.error.withOpacity(0.5)
          : AppTheme.success.withOpacity(0.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                _isRecordingVoice ? '🔴' : '✅',
                style: const TextStyle(fontSize: 20),
              ),
              const SizedBox(width: 12),
              Text(
                _isRecordingVoice ? 'LISTENING...' : 'VOICE COMMAND',
                style: TextStyle(
                  color: _isRecordingVoice ? AppTheme.error : AppTheme.success,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
          if (_destination.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.darkBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _destination,
                style: const TextStyle(color: Colors.white, fontSize: 14),
              ),
            ),
          ],
          if (_isRecordingVoice)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: RecordingIndicator(
                text: 'Speak your destination...',
                isRecording: true,
              ),
            ),
          if (_isNavigating)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                children: [
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppTheme.info,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Processing navigation...',
                    style: TextStyle(color: AppTheme.info),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildNavigationCard() {
    return GradientCard(
      borderColor: AppTheme.success.withOpacity(0.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Text('🧭', style: TextStyle(fontSize: 20)),
                  const SizedBox(width: 12),
                  Text(
                    'ROUTE INSTRUCTIONS',
                    style: TextStyle(
                      color: AppTheme.success,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.volume_up, color: AppTheme.success, size: 20),
                    onPressed: _speakNavigationInstructions,
                  ),
                  IconButton(
                    icon: const Icon(Icons.stop, color: AppTheme.warning, size: 20),
                    onPressed: _stopSpeaking,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Distance & Duration
          Row(
            children: [
              _buildStatChip('📏', 'Distance', _distance),
              const SizedBox(width: 12),
              _buildStatChip('⏱️', 'Duration', _duration),
            ],
          ),

          const SizedBox(height: 16),

          // Instructions
          Container(
            constraints: const BoxConstraints(maxHeight: 200),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.darkBg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.success.withOpacity(0.3)),
            ),
            child: SingleChildScrollView(
              child: Text(
                _routeInstructions,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 13,
                  height: 1.6,
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          GradientButton(
            text: 'Open in Google Maps',
            icon: Icons.navigation,
            gradient: const LinearGradient(
              colors: [AppTheme.success, Color(0xFF059669)],
            ),
            onPressed: () {
              final url = 'https://www.google.com/maps/dir/?api=1&origin=$_latitude,$_longitude&destination=$_destination';
              launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip(String emoji, String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.darkBg.withOpacity(0.5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.success.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withOpacity(0.6),
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlacesCard() {
    return GradientCard(
      borderColor: AppTheme.warning.withOpacity(0.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('📍', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 12),
              Text(
                'NEARBY PLACES (${_places.length})',
                style: TextStyle(
                  color: AppTheme.warning,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Places List
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _places.length > 5 ? 5 : _places.length,
            itemBuilder: (context, index) {
              final place = _places[index];
              return _buildPlaceItem(place);
            },
          ),

          if (_places.length > 5)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                '+ ${_places.length - 5} more places',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 12,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPlaceItem(Map<String, dynamic> place) {
    final name = place['name'] ?? 'Unknown';
    final address = place['address'] ?? '';
    final rating = place['rating'];

    return GestureDetector(
      onTap: () => _navigateToPlace(place),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.darkBg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.warning.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (address.isNotEmpty)
                    Text(
                      address,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.5),
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            if (rating != null && rating != 'N/A')
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.warning.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.star, color: AppTheme.warning, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      rating.toString(),
                      style: const TextStyle(
                        color: AppTheme.warning,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(width: 8),
            Icon(
              Icons.navigation,
              color: AppTheme.warning.withOpacity(0.7),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVoiceFAB() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Voice Stop Button (for TTS)
        FloatingActionButton(
          heroTag: 'stopTTS',
          onPressed: () {
            SpeechService.stop();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Row(
                  children: [
                    Icon(Icons.volume_off, color: Colors.white, size: 20),
                    SizedBox(width: 8),
                    Text('Voice stopped'),
                  ],
                ),
                backgroundColor: AppTheme.error,
                duration: const Duration(seconds: 1),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            );
          },
          backgroundColor: AppTheme.error,
          mini: true,
          child: const Icon(Icons.stop, color: Colors.white),
        ),
        const SizedBox(height: 12),
        // Mic Button (for voice navigation)
        FloatingActionButton.large(
          heroTag: 'voiceNav',
          onPressed: _startVoiceNavigation,
          backgroundColor: _isRecordingVoice ? AppTheme.warning : const Color(0xFF8B5CF6),
          child: Icon(
            _isRecordingVoice ? Icons.mic : Icons.mic,
            color: Colors.white,
            size: 32,
          ),
        ),
      ],
    );
  }
}
