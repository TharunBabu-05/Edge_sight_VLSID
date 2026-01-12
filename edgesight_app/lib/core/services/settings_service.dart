import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const String _backendIpKey = 'backend_ip';
  static const String _backendPortKey = 'backend_port';
  
  static const String defaultIp = '192.168.0.105';
  static const int defaultPort = 5000;
  
  static SharedPreferences? _prefs;
  
  static Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
  }
  
  static String getBackendIp() {
    return _prefs?.getString(_backendIpKey) ?? defaultIp;
  }
  
  static Future<void> setBackendIp(String ip) async {
    await _prefs?.setString(_backendIpKey, ip);
  }
  
  static int getBackendPort() {
    return _prefs?.getInt(_backendPortKey) ?? defaultPort;
  }
  
  static Future<void> setBackendPort(int port) async {
    await _prefs?.setInt(_backendPortKey, port);
  }
  
  static String getBackendUrl() {
    final ip = getBackendIp();
    final port = getBackendPort();
    return 'http://$ip:$port';
  }
  
  static Future<void> resetToDefaults() async {
    await _prefs?.remove(_backendIpKey);
    await _prefs?.remove(_backendPortKey);
  }
}
