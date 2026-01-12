import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/database_service.dart';
import '../widgets/gradient_background.dart';

class ParentalScreen extends StatefulWidget {
  const ParentalScreen({Key? key}) : super(key: key);

  @override
  State<ParentalScreen> createState() => _ParentalScreenState();
}

class _ParentalScreenState extends State<ParentalScreen> {
  final FlutterTts _flutterTts = FlutterTts();
  final DatabaseService _db = DatabaseService.instance;
  final TextEditingController _pinController = TextEditingController();
  
  String userId = 'default_user';
  bool _isAuthenticated = false;
  bool _isLoading = true;
  Map<String, dynamic>? _settings;

  @override
  void initState() {
    super.initState();
    _initUser();
    _initTts();
    _speak("Parental control mode. Please enter PIN to continue.");
  }

  Future<void> _initUser() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      userId = prefs.getString('user_id') ?? 'default_user';
    });
    await _loadSettings();
  }

  Future<void> _initTts() async {
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setSpeechRate(1.0);
    await _flutterTts.setVolume(1.0);
  }

  Future<void> _loadSettings() async {
    final settings = await _db.getParentalSettings(userId);
    setState(() {
      _settings = settings;
      _isLoading = false;
    });
  }

  Future<void> _speak(String text) async {
    if (text.isNotEmpty) {
      await _flutterTts.speak(text);
    }
  }

  Future<void> _verifyPin() async {
    final pin = _pinController.text;
    
    if (_settings == null) {
      // No settings exist, create new PIN
      await _db.saveParentalSettings(userId, 60, pin);
      await _speak("PIN created successfully. You can now access parental controls.");
      setState(() {
        _isAuthenticated = true;
      });
      await _loadSettings();
    } else {
      // Verify existing PIN
      final isValid = await _db.verifyParentalPin(userId, pin);
      if (isValid) {
        await _speak("PIN verified. Access granted.");
        setState(() {
          _isAuthenticated = true;
        });
      } else {
        await _speak("Incorrect PIN. Access denied.");
        _pinController.clear();
      }
    }
  }

  @override
  void dispose() {
    _flutterTts.stop();
    _pinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: _isLoading
              ? Center(child: CircularProgressIndicator())
              : _isAuthenticated
                  ? _buildControlPanel()
                  : _buildPinEntry(),
        ),
      ),
    );
  }

  Widget _buildPinEntry() {
    return Column(
      children: [
        _buildHeader(),
        Expanded(
          child: Center(
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 32),
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.3),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.shield,
                    color: Colors.blue,
                    size: 60,
                  ),
                  SizedBox(height: 20),
                  Text(
                    _settings == null ? 'Create PIN' : 'Enter PIN',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    _settings == null
                        ? 'Create a 4-digit PIN to secure parental controls'
                        : 'Enter your 4-digit PIN to access controls',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                  SizedBox(height: 30),
                  TextField(
                    controller: _pinController,
                    obscureText: true,
                    maxLength: 4,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      letterSpacing: 10,
                    ),
                    decoration: InputDecoration(
                      counterText: '',
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.1),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      hintText: '••••',
                      hintStyle: TextStyle(color: Colors.white30),
                    ),
                  ),
                  SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _verifyPin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      _settings == null ? 'Create PIN' : 'Verify',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildControlPanel() {
    final timeLimit = _settings?['time_limit'] ?? 60;
    final restrictedTopics = _settings?['restricted_topics'] ?? '';
    
    return Column(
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
                  _buildSettingCard(
                    'Time Limit',
                    '$timeLimit minutes per day',
                    Icons.timer,
                    Colors.blue,
                  ),
                  SizedBox(height: 15),
                  _buildSettingCard(
                    'Restricted Topics',
                    restrictedTopics.isEmpty ? 'None' : restrictedTopics,
                    Icons.block,
                    Colors.red,
                  ),
                  SizedBox(height: 15),
                  _buildSettingCard(
                    'Usage History',
                    'View app usage logs',
                    Icons.history,
                    Colors.green,
                  ),
                  SizedBox(height: 30),
                  Center(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          _isAuthenticated = false;
                        });
                        _pinController.clear();
                      },
                      icon: Icon(Icons.lock),
                      label: Text('Lock Controls'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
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
                'PARENTAL CONTROL',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                'Manage app usage',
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

  Widget _buildSettingCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: Colors.white30),
        ],
      ),
    );
  }
}
