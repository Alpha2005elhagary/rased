import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsViewModel extends ChangeNotifier {
  bool alwaysOn = true;
  bool kioskMode = true;
  bool autoRestart = true;
  bool wifiOnlySync = false;
  bool autoTheme = true;
  String heartbeatInterval = '30s';
  bool darkMode = false;

  SettingsViewModel() {
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    alwaysOn = p.getBool('alwaysOn') ?? true;
    kioskMode = p.getBool('kioskMode') ?? true;
    autoRestart = p.getBool('autoRestart') ?? true;
    wifiOnlySync = p.getBool('wifiOnlySync') ?? false;
    autoTheme = p.getBool('autoTheme') ?? true;
    heartbeatInterval = p.getString('heartbeatInterval') ?? '30s';
    darkMode = p.getBool('darkMode') ?? false;
    notifyListeners();
  }

  Future<void> _save(String k, dynamic v) async {
    final p = await SharedPreferences.getInstance();
    if (v is bool) await p.setBool(k, v);
    if (v is String) await p.setString(k, v);
  }

  void setAlwaysOn(bool v) { alwaysOn = v; _save('alwaysOn', v); notifyListeners(); }
  void setKioskMode(bool v) { kioskMode = v; _save('kioskMode', v); notifyListeners(); }
  void setAutoRestart(bool v) { autoRestart = v; _save('autoRestart', v); notifyListeners(); }
  void setWifiOnlySync(bool v) { wifiOnlySync = v; _save('wifiOnlySync', v); notifyListeners(); }
  void setAutoTheme(bool v) { autoTheme = v; _save('autoTheme', v); notifyListeners(); }
  void setHeartbeat(String v) { heartbeatInterval = v; _save('heartbeatInterval', v); notifyListeners(); }
  void setDarkMode(bool v) { darkMode = v; _save('darkMode', v); notifyListeners(); }
}
