import 'package:flutter/material.dart';
import 'package:euroaqua_shared/euroaqua_shared.dart';

/// Central app state: holds the API client, current user, and auth state.
/// Exposed to the widget tree via Provider.
class AppState extends ChangeNotifier {
  final ApiClient api = ApiClient();

  User? _user;
  bool _loading = true;
  String? _error;
  int _unreadNotifications = 0;

  User? get user => _user;
  bool get loading => _loading;
  bool get isLoggedIn => _user != null;
  String? get error => _error;
  int get unreadCount => _unreadNotifications;

  AppState() {
    _init();
  }

  Future<void> _init() async {
    await api.loadTokens();
    api.baseUrl = await ApiClient.getStoredBaseUrl();
    if (api.hasCustomerToken) {
      try {
        _user = await api.getMe();
        await refreshNotifications();
      } catch (_) {
        await api.clearCustomerToken();
      }
    }
    _loading = false;
    notifyListeners();
  }

  void setBaseUrl(String url) {
    api.baseUrl = url;
    ApiClient.setBaseUrl(url);
    notifyListeners();
  }

  Future<void> refreshUser() async {
    try {
      _user = await api.getMe();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> refreshNotifications() async {
    try {
      final notifs = await api.getNotifications();
      _unreadNotifications = notifs.where((n) => !n.isRead).length;
      notifyListeners();
    } catch (_) {}
  }

  Future<void> logout() async {
    await api.clearCustomerToken();
    _user = null;
    notifyListeners();
  }

  Future<void> onLoggedIn(User user) async {
    _user = user;
    await refreshNotifications();
    notifyListeners();
  }
}
