import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/database_service.dart';
import '../widgets/gradient_background.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final FlutterTts _flutterTts = FlutterTts();
  final DatabaseService _db = DatabaseService.instance;
  
  String userId = 'default_user';
  double _speechSpeed = 1.0;
  double _volume = 1.0;
  String _voiceType = 'default';

  @override
  void initState() {
    super.initState();
    _initUser();
    _initTts();
    _loadSettings();
  }

  Future<void> _initUser() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      userId = prefs.getString('user_id') ?? 'default_user';
    });
  }

  Future<void> _initTts() async {
    await _flutterTts.setLanguage("en-US");
  }

  Future<void> _loadSettings() async {
    final settings = await _db.getUserSettings(userId);
    if (settings != null) {
      setState(() {
        _speechSpeed = (settings['speech_speed'] as num).toDouble();
        _volume = (settings['volume'] as num).toDouble();
        _voiceType = settings['voice_type'] as String;
      });
      await _applySettings();
    }
  }

  Future<void> _applySettings() async {
    await _flutterTts.setSpeechRate(_speechSpeed);
    await _flutterTts.setVolume(_volume);
  }

  Future<void> _saveSettings() async {
    await _db.saveUserSettings(
      userId,
      speechSpeed: _speechSpeed,
      volume: _volume,
      voiceType: _voiceType,
    );
    await _applySettings();
    await _speak("Settings saved successfully.");
  }

  Future<void> _speak(String text) async {
    if (text.isNotEmpty) {
      await _flutterTts.speak(text);
    }
  }

  @override
  void dispose() {
    _flutterTts.stop();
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
              Expanded(
                child: SingleChildScrollView(
                  child: Container(
                    margin: EdgeInsets.all(16),
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionTitle('Voice Settings'),
                        SizedBox(height: 20),
                        _buildSliderSetting(
                          'Speech Speed',
                          _speechSpeed,
                          0.5,
                          2.0,
                          (value) {
                            setState(() {
                              _speechSpeed = value;
                            });
                          },
                        ),
                        SizedBox(height: 20),
                        _buildSliderSetting(
                          'Volume',
                          _volume,
                          0.0,
                          1.0,
                          (value) {
                            setState(() {
                              _volume = value;
                            });
                          },
                        ),
                        SizedBox(height: 30),
                        _buildSectionTitle('Accessibility'),
                        SizedBox(height: 15),
                        _buildToggleSetting(
                          'High Contrast Mode',
                          false,
                          (value) {},
                        ),
                        _buildToggleSetting(
                          'Large Text',
                          false,
                          (value) {},
                        ),
                        SizedBox(height: 30),
                        _buildSectionTitle('Account'),
                        SizedBox(height: 15),
                        _buildInfoItem('User ID', userId),
                        SizedBox(height: 30),
                        Center(
                          child: Column(
                            children: [
                              ElevatedButton.icon(
                                onPressed: _saveSettings,
                                icon: Icon(Icons.save),
                                label: Text('Save Settings'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 30,
                                    vertical: 15,
                                  ),
                                ),
                              ),
                              SizedBox(height: 10),
                              TextButton.icon(
                                onPressed: () => _speak(
                                  "This is a test of the current voice settings.",
                                ),
                                icon: Icon(Icons.volume_up, color: Colors.white),
                                label: Text(
                                  'Test Voice',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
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
      padding: EdgeInsets.all(20),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SETTINGS',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                'Customize your experience',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildSliderSetting(
    String label,
    double value,
    double min,
    double max,
    Function(double) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
            Text(
              value.toStringAsFixed(1),
              style: TextStyle(
                color: Colors.blue,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        SizedBox(height: 10),
        SliderTheme(
          data: SliderThemeData(
            activeTrackColor: Colors.blue,
            inactiveTrackColor: Colors.blue.withOpacity(0.3),
            thumbColor: Colors.white,
            overlayColor: Colors.blue.withOpacity(0.2),
          ),
          child: Slider(
            value: value,
            min: min,
            max: max,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  Widget _buildToggleSetting(
    String label,
    bool value,
    Function(bool) onChanged,
  ) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: Colors.blue,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
