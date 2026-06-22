import 'package:flutter/material.dart';
import 'package:euroaqua_shared/euroaqua_shared.dart';

/// Admin app state: holds API client and admin session.
class AdminState extends ChangeNotifier {
  final ApiClient api = ApiClient();

  Map<String, dynamic>? _admin;
  bool _loading = true;
  String? _error;
  String _selectedPage = 'dashboard';

  Map<String, dynamic>? get admin => _admin;
  bool get loading => _loading;
  bool get isLoggedIn => _admin != null;
  String? get error => _error;
  String get selectedPage => _selectedPage;

  AdminState() {
    _init();
  }

  Future<void> _init() async {
    await api.loadTokens();
    api.baseUrl = await ApiClient.getStoredBaseUrl();
    if (api.hasAdminToken) {
      // Token exists — admin is "logged in" from session
      _admin = {'email': 'admin'};
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    _error = null;
    notifyListeners();
    try {
      final data = await api.adminLogin(email, password);
      _admin = data['admin'];
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  void logout() {
    api.clearAdminToken();
    _admin = null;
    _selectedPage = 'dashboard';
    notifyListeners();
  }

  void selectPage(String page) {
    _selectedPage = page;
    notifyListeners();
  }
}
