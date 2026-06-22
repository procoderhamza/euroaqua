import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';
import 'env.dart';

/// Custom exception carrying the server error message.
class ApiException implements Exception {
  final int statusCode;
  final String message;
  ApiException(this.statusCode, this.message);
  @override
  String toString() => message;
}

/// Typed client for the EuroAqua backend.
/// Base URL defaults to localhost:4000 — override for production.
class ApiClient {
  static const String _baseUrlKey = 'euroaqua_base_url';
  static const String _customerTokenKey = 'euroaqua_customer_token';
  static const String _adminTokenKey = 'euroaqua_admin_token';
  static const String _userIdKey = 'euroaqua_user_id';
  static const String _userNameKey = 'euroaqua_user_name';
  static const String _userPhoneKey = 'euroaqua_user_phone';

  String baseUrl;
  String? _customerToken;
  String? _adminToken;

  ApiClient({String? baseUrl}) : baseUrl = baseUrl ?? EuroAquaEnv.defaultBackendUrl;

  // ── Config persistence ──────────────────────────────────────
  static Future<String> getStoredBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_baseUrlKey) ?? EuroAquaEnv.defaultBackendUrl;
  }

  static Future<void> setBaseUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_baseUrlKey, url);
  }

  Future<void> loadTokens() async {
    final prefs = await SharedPreferences.getInstance();
    _customerToken = prefs.getString(_customerTokenKey);
    _adminToken = prefs.getString(_adminTokenKey);
  }

  Future<void> clearCustomerToken() async {
    _customerToken = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_customerTokenKey);
    await prefs.remove(_userIdKey);
    await prefs.remove(_userNameKey);
    await prefs.remove(_userPhoneKey);
  }

  Future<void> clearAdminToken() async {
    _adminToken = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_adminTokenKey);
  }

  bool get hasCustomerToken => _customerToken != null;
  bool get hasAdminToken => _adminToken != null;

  // ── Core HTTP helpers ───────────────────────────────────────
  Future<http.Response> _rawRequest(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? query,
    bool useAdminToken = false,
    bool useCustomerToken = false,
  }) async {
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: query);
    final headers = <String, String>{'Content-Type': 'application/json'};

    if (useAdminToken && _adminToken != null) {
      headers['Authorization'] = 'Bearer $_adminToken';
    } else if (useCustomerToken && _customerToken != null) {
      headers['Authorization'] = 'Bearer $_customerToken';
    }

    http.Response res;
    switch (method) {
      case 'GET':
        res = await http.get(uri, headers: headers);
        break;
      case 'POST':
        res = await http.post(uri, headers: headers, body: jsonEncode(body));
        break;
      case 'PUT':
        res = await http.put(uri, headers: headers, body: jsonEncode(body));
        break;
      case 'PATCH':
        res = await http.patch(uri, headers: headers, body: jsonEncode(body));
        break;
      case 'DELETE':
        res = await http.delete(uri, headers: headers);
        break;
      default:
        throw ApiException(500, 'Unsupported method');
    }

    // Decode just enough to surface a server error message.
    if (res.statusCode >= 400) {
      String message = 'Request failed';
      try {
        final decoded = jsonDecode(res.body);
        if (decoded is Map<String, dynamic> && decoded['error'] is String) {
          message = decoded['error'] as String;
        }
      } catch (_) {
        if (res.body.isNotEmpty) message = res.body;
      }
      throw ApiException(res.statusCode, message);
    }
    return res;
  }

  /// Request an endpoint whose body is a JSON object.
  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? query,
    bool useAdminToken = false,
    bool useCustomerToken = false,
  }) async {
    final res = await _rawRequest(method, path,
        body: body,
        query: query,
        useAdminToken: useAdminToken,
        useCustomerToken: useCustomerToken);
    if (res.body.isEmpty) return <String, dynamic>{};
    final decoded = jsonDecode(res.body);
    if (decoded is Map<String, dynamic>) return decoded;
    if (decoded is List) return {'_list': decoded};
    throw ApiException(500, 'Invalid server response');
  }

  /// Request an endpoint whose body is a JSON array.
  Future<List<dynamic>> _requestList(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? query,
    bool useAdminToken = false,
    bool useCustomerToken = false,
  }) async {
    final res = await _rawRequest(method, path,
        body: body,
        query: query,
        useAdminToken: useAdminToken,
        useCustomerToken: useCustomerToken);
    if (res.body.isEmpty) return <dynamic>[];
    final decoded = jsonDecode(res.body);
    if (decoded is List) return decoded;
    if (decoded is Map<String, dynamic>) {
      for (final value in decoded.values) {
        if (value is List) return value;
      }
      return <dynamic>[];
    }
    return <dynamic>[];
  }

  // ════════════════════════════════════════════════════════════
  //  CUSTOMER AUTH
  // ════════════════════════════════════════════════════════════

  Future<void> requestOtp(String phone) async {
    await _request('POST', '/auth/otp/request', body: {'phone': phone});
  }

  Future<User> verifyOtp(String phone, String code) async {
    final data = await _request('POST', '/auth/otp/verify', body: {'phone': phone, 'code': code});
    _customerToken = data['token'] as String;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_customerTokenKey, _customerToken!);

    final u = data['user'] as Map<String, dynamic>;
    await prefs.setString(_userIdKey, u['id'] as String);
    await prefs.setString(_userPhoneKey, u['phone'] as String);
    if (u['name'] != null) await prefs.setString(_userNameKey, u['name'] as String);

    return User.fromJson({...u, 'createdAt': u['createdAt'] ?? DateTime.now().toIso8601String()});
  }

  Future<Map<String, dynamic>> adminLogin(String email, String password) async {
    final data = await _request('POST', '/auth/admin/login', body: {'email': email, 'password': password});
    _adminToken = (data['token'] as String?) ?? '';
    if (_adminToken!.isNotEmpty) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_adminTokenKey, _adminToken!);
    }
    return data;
  }

  // ════════════════════════════════════════════════════════════
  //  CUSTOMER ENDPOINTS
  // ════════════════════════════════════════════════════════════

  Future<User> getMe() async {
    final data = await _request('GET', '/customer/me', useCustomerToken: true);
    return User.fromJson(data);
  }

  Future<User> updateProfile({String? name}) async {
    final data = await _request('PUT', '/customer/me', body: {'name': name}, useCustomerToken: true);
    final prefs = await SharedPreferences.getInstance();
    if (name != null) await prefs.setString(_userNameKey, name);
    return User.fromJson({...data, 'createdAt': data['createdAt'] ?? DateTime.now().toIso8601String()});
  }

  Future<List<Reward>> getRewards({String? category}) async {
    final list = await _requestList('GET', '/customer/rewards',
        query: category != null ? {'category': category} : null, useCustomerToken: true);
    return list.map((e) => Reward.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<ScanResult> scan(String qrToken) async {
    final data = await _request('POST', '/customer/scan', body: {'token': qrToken}, useCustomerToken: true);
    return ScanResult.fromJson(data);
  }

  Future<RedeemResult> redeem(String rewardId) async {
    final data = await _request('POST', '/customer/redeem', body: {'rewardId': rewardId}, useCustomerToken: true);
    return RedeemResult.fromJson(data);
  }

  Future<List<ActivityItem>> getActivity({int page = 1}) async {
    final list = await _requestList('GET', '/customer/activity', query: {'page': '$page'}, useCustomerToken: true);
    return list.map((e) => ActivityItem.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<AppNotification>> getNotifications() async {
    final list = await _requestList('GET', '/customer/notifications', useCustomerToken: true);
    return list.map((e) => AppNotification.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> markNotificationRead(String id) async {
    await _request('PUT', '/customer/notifications/$id/read', useCustomerToken: true);
  }

  // ════════════════════════════════════════════════════════════
  //  ADMIN ENDPOINTS
  // ════════════════════════════════════════════════════════════

  Future<DashboardData> getDashboard() async {
    final data = await _request('GET', '/admin/dashboard', useAdminToken: true);
    return DashboardData.fromJson(data);
  }

  Future<List<Reward>> adminGetRewards() async {
    final list = await _requestList('GET', '/admin/rewards', useAdminToken: true);
    return list.map((e) => Reward.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Reward> adminCreateReward(Map<String, dynamic> reward) async {
    final data = await _request('POST', '/admin/rewards', body: reward, useAdminToken: true);
    return Reward.fromJson(data);
  }

  Future<Reward> adminUpdateReward(String id, Map<String, dynamic> fields) async {
    final data = await _request('PUT', '/admin/rewards/$id', body: fields, useAdminToken: true);
    return Reward.fromJson(data);
  }

  Future<void> adminDeleteReward(String id) async {
    await _request('DELETE', '/admin/rewards/$id', useAdminToken: true);
  }

  Future<void> adminToggleReward(String id) async {
    await _request('PATCH', '/admin/rewards/$id/toggle', useAdminToken: true);
  }

  Future<List<Product>> adminGetProducts() async {
    final list = await _requestList('GET', '/admin/products', useAdminToken: true);
    return list.map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Product> adminCreateProduct(Map<String, dynamic> product) async {
    final data = await _request('POST', '/admin/products', body: product, useAdminToken: true);
    return Product.fromJson(data);
  }

  Future<void> adminUpdateProduct(String id, Map<String, dynamic> fields) async {
    await _request('PUT', '/admin/products/$id', body: fields, useAdminToken: true);
  }

  Future<void> adminDeleteProduct(String id) async {
    await _request('DELETE', '/admin/products/$id', useAdminToken: true);
  }

  Future<List<QrCode>> adminGenerateQr(String productId, {int count = 10}) async {
    final data = await _request('POST', '/admin/products/$productId/qr-generate',
        body: {'count': count}, useAdminToken: true);
    final list = (data['qrCodes'] as List).cast<Map<String, dynamic>>();
    return list.map((e) => QrCode.fromJson(e)).toList();
  }

  Future<List<QrCode>> adminDownloadQr(String productId) async {
    final data = await _request('GET', '/admin/products/$productId/qr-download', useAdminToken: true);
    final list = (data['qrCodes'] as List).cast<Map<String, dynamic>>();
    return list.map((e) => QrCode.fromJson(e)).toList();
  }

  Future<List<User>> adminGetUsers({String? search, int page = 1}) async {
    final data = await _request('GET', '/admin/users',
        query: {'page': '$page', if (search != null) 'search': search}, useAdminToken: true);
    final list = (data['users'] as List).cast<Map<String, dynamic>>();
    return list
        .map((e) => User.fromJson(
              {...e, 'createdAt': e['createdAt'] ?? DateTime.now().toIso8601String()},
            ))
        .toList();
  }

  Future<void> adminToggleBlockUser(String id) async {
    await _request('PATCH', '/admin/users/$id/block', useAdminToken: true);
  }

  Future<void> adminAdjustPoints(String id, int amount, String reason) async {
    await _request('POST', '/admin/users/$id/points',
        body: {'amount': amount, 'reason': reason}, useAdminToken: true);
  }

  Future<Map<String, dynamic>> adminGetTransactions({String? type, int page = 1}) async {
    return _request('GET', '/admin/transactions',
        query: {'page': '$page', if (type != null) 'type': type}, useAdminToken: true);
  }

  Future<List<User>> adminGetNotifyUsers() async {
    final list = await _requestList('GET', '/admin/notify/users-list', useAdminToken: true);
    return list
        .map((e) => User.fromJson(
              {...(e as Map<String, dynamic>), 'points': 0, 'createdAt': DateTime.now().toIso8601String()},
            ))
        .toList();
  }

  Future<void> adminSendNotification({required String title, required String body, String? userId}) async {
    await _request('POST', '/admin/notify',
        body: {'title': title, 'body': body, if (userId != null) 'userId': userId}, useAdminToken: true);
  }

  // ── Admin: Redemption Management ─────────────────────────────

  /// Get all redemptions (optionally filtered by status).
  Future<Map<String, dynamic>> adminGetRedemptions({String? status, int page = 1}) async {
    return _request('GET', '/admin/redemptions',
        query: {'page': '$page', if (status != null) 'status': status}, useAdminToken: true);
  }

  /// Update redemption status (approve, ready, picked_up, rejected).
  Future<void> adminUpdateRedemptionStatus(String id, String status, {String? notes}) async {
    await _request('PATCH', '/admin/redemptions/$id/status',
        body: {'status': status, if (notes != null) 'notes': notes}, useAdminToken: true);
  }

  // ── Admin: Standalone QR Generation ──────────────────────────

  /// Generate QR codes with a custom label and points value (not tied to a product).
  Future<Map<String, dynamic>> adminGenerateStandaloneQr({
    required String label,
    required int pointsValue,
    int count = 10,
  }) async {
    return _request('POST', '/admin/qr-generate',
        body: {'label': label, 'pointsValue': pointsValue, 'count': count}, useAdminToken: true);
  }

  /// Get all QR codes (optionally filtered by status).
  Future<Map<String, dynamic>> adminGetQrCodes({String? status, int page = 1}) async {
    return _request('GET', '/admin/qr-codes',
        query: {'page': '$page', if (status != null) 'status': status}, useAdminToken: true);
  }
}
