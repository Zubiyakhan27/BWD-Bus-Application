import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Replaces the website's localStorage ("bwdLanguage" / "selectedTransport").
class AppState extends ChangeNotifier {
  AppState._();
  static final AppState instance = AppState._();

  SharedPreferences? _prefs;
  String _lang = 'en';
  String? _selectedTransport;

  String get lang => _lang;
  String? get selectedTransport => _selectedTransport;

  Future<void> load() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      final saved = _prefs!.getString('bwdLanguage');
      if (saved == 'en' || saved == 'hi' || saved == 'mr') {
        _lang = saved!;
      }
      _selectedTransport = _prefs!.getString('selectedTransport');
    } catch (_) {
      // The app stays usable even if storage is unavailable.
    }
  }

  void setLang(String lang) {
    if (lang == _lang) return;
    _lang = lang;
    try {
      _prefs?.setString('bwdLanguage', lang);
    } catch (_) {}
    notifyListeners();
  }

  void setTransport(String id) {
    _selectedTransport = id;
    try {
      _prefs?.setString('selectedTransport', id);
    } catch (_) {}
  }
}
