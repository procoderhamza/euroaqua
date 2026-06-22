// ── EuroAqua shared data models ─────────────────────────────────
// Mirror the backend Prisma schema. Plain Dart classes with fromJson/toJson.

class User {
  final String id;
  final String phone;
  final String? name;
  final int points;
  final int totalScans;
  final int monthlyEarned;
  final bool blocked;
  final DateTime createdAt;

  User({
    required this.id,
    required this.phone,
    this.name,
    required this.points,
    this.totalScans = 0,
    this.monthlyEarned = 0,
    this.blocked = false,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> j) => User(
        id: j['id'] as String,
        phone: j['phone'] as String,
        name: j['name'] as String?,
        points: (j['points'] as num).toInt(),
        totalScans: (j['totalScans'] as num?)?.toInt() ?? 0,
        monthlyEarned: (j['monthlyEarned'] as num?)?.toInt() ?? 0,
        blocked: j['blocked'] as bool? ?? false,
        createdAt: DateTime.parse(j['createdAt'] as String),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'phone': phone,
        'name': name,
        'points': points,
        'totalScans': totalScans,
        'monthlyEarned': monthlyEarned,
        'blocked': blocked,
        'createdAt': createdAt.toIso8601String(),
      };

  User copyWith({
    String? name,
    int? points,
    int? totalScans,
    int? monthlyEarned,
    bool? blocked,
  }) =>
      User(
        id: id,
        phone: phone,
        name: name ?? this.name,
        points: points ?? this.points,
        totalScans: totalScans ?? this.totalScans,
        monthlyEarned: monthlyEarned ?? this.monthlyEarned,
        blocked: blocked ?? this.blocked,
        createdAt: createdAt,
      );
}

class Product {
  final String id;
  final String name;
  final String? description;
  final int pointsValue;
  final String category;
  final String modelCode;
  final DateTime createdAt;

  Product({
    required this.id,
    required this.name,
    this.description,
    required this.pointsValue,
    required this.category,
    required this.modelCode,
    required this.createdAt,
  });

  factory Product.fromJson(Map<String, dynamic> j) => Product(
        id: j['id'] as String,
        name: j['name'] as String,
        description: j['description'] as String?,
        pointsValue: (j['pointsValue'] as num).toInt(),
        category: j['category'] as String,
        modelCode: j['modelCode'] as String,
        createdAt: DateTime.parse(j['createdAt'] as String),
      );
}

class Reward {
  final String id;
  final String icon;
  final String name;
  final String? description;
  final int pointsCost;
  final String category;
  final bool popular;
  final bool active;

  Reward({
    required this.id,
    required this.icon,
    required this.name,
    this.description,
    required this.pointsCost,
    required this.category,
    this.popular = false,
    this.active = true,
  });

  factory Reward.fromJson(Map<String, dynamic> j) => Reward(
        id: j['id'] as String,
        icon: j['icon'] as String? ?? '🎁',
        name: j['name'] as String,
        description: j['description'] as String?,
        pointsCost: (j['pointsCost'] as num).toInt(),
        category: j['category'] as String,
        popular: j['popular'] as bool? ?? false,
        active: j['active'] as bool? ?? true,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'icon': icon,
        'name': name,
        'description': description,
        'pointsCost': pointsCost,
        'category': category,
        'popular': popular,
        'active': active,
      };
}

class QrCode {
  final String id;
  final String token;
  final String? label;
  final String? productId;
  final int pointsValue;
  final String status; // active | scanned
  final DateTime createdAt;

  QrCode({
    required this.id,
    required this.token,
    this.label,
    this.productId,
    this.pointsValue = 0,
    required this.status,
    required this.createdAt,
  });

  factory QrCode.fromJson(Map<String, dynamic> j) => QrCode(
        id: j['id'] as String,
        token: j['token'] as String,
        label: j['label'] as String?,
        productId: j['productId'] as String?,
        pointsValue: (j['pointsValue'] as num?)?.toInt() ?? 0,
        status: j['status'] as String? ?? 'active',
        createdAt: DateTime.parse(j['createdAt'] as String),
      );
}

class ActivityItem {
  final String id;
  final String type; // scan | redemption
  final String title;
  final String subtitle;
  final int points;
  final DateTime createdAt;

  ActivityItem({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.points,
    required this.createdAt,
  });

  factory ActivityItem.fromJson(Map<String, dynamic> j) => ActivityItem(
        id: j['id'] as String,
        type: j['type'] as String,
        title: j['title'] as String,
        subtitle: j['subtitle'] as String,
        points: (j['points'] as num).toInt(),
        createdAt: DateTime.parse(j['createdAt'] as String),
      );
}

class AppNotification {
  final String id;
  final String? userId;
  final String title;
  final String body;
  final DateTime createdAt;
  final DateTime? readAt;

  AppNotification({
    required this.id,
    this.userId,
    required this.title,
    required this.body,
    required this.createdAt,
    this.readAt,
  });

  bool get isRead => readAt != null;

  factory AppNotification.fromJson(Map<String, dynamic> j) => AppNotification(
        id: j['id'] as String,
        userId: j['userId'] as String?,
        title: j['title'] as String,
        body: j['body'] as String,
        createdAt: DateTime.parse(j['createdAt'] as String),
        readAt: j['readAt'] != null ? DateTime.parse(j['readAt'] as String) : null,
      );
}

class ScanResult {
  final bool success;
  final int points;
  final String productName;
  final String? productDescription;
  final String? modelCode;
  final String? warranty;
  final _UserStats user;

  ScanResult({
    required this.success,
    required this.points,
    required this.productName,
    this.productDescription,
    this.modelCode,
    this.warranty,
    required this.user,
  });

  factory ScanResult.fromJson(Map<String, dynamic> j) => ScanResult(
        success: j['success'] as bool,
        points: (j['points'] as num).toInt(),
        productName: j['productName'] as String? ?? j['product']?['name'] as String? ?? 'EuroAqua Product',
        productDescription: j['productDescription'] as String?,
        modelCode: j['modelCode'] as String?,
        warranty: j['warranty'] as String?,
        user: _UserStats.fromJson(j['user'] as Map<String, dynamic>),
      );
}

class _UserStats {
  final int points;
  final int totalScans;
  final int monthlyEarned;
  _UserStats({required this.points, required this.totalScans, required this.monthlyEarned});
  factory _UserStats.fromJson(Map<String, dynamic> j) => _UserStats(
        points: (j['points'] as num).toInt(),
        totalScans: (j['totalScans'] as num).toInt(),
        monthlyEarned: (j['monthlyEarned'] as num).toInt(),
      );
}

class RedeemResult {
  final bool success;
  final String code;
  final int pointsDeducted;
  final int remainingPoints;
  final String? message;
  final Map<String, dynamic>? reward;

  RedeemResult({
    required this.success,
    required this.code,
    required this.pointsDeducted,
    required this.remainingPoints,
    this.message,
    this.reward,
  });
  factory RedeemResult.fromJson(Map<String, dynamic> j) => RedeemResult(
        success: j['success'] as bool,
        code: j['code'] as String,
        pointsDeducted: (j['pointsDeducted'] as num).toInt(),
        remainingPoints: (j['remainingPoints'] as num).toInt(),
        message: j['message'] as String?,
        reward: j['reward'] as Map<String, dynamic>?,
      );
}

// ── Admin-side models ────────────────────────────────────────────

class DashboardData {
  final DashboardStats stats;
  final List<MonthlyData> monthlyData;
  final RecentTransactions recentTransactions;

  DashboardData({
    required this.stats,
    required this.monthlyData,
    required this.recentTransactions,
  });

  factory DashboardData.fromJson(Map<String, dynamic> j) => DashboardData(
        stats: DashboardStats.fromJson(j['stats'] as Map<String, dynamic>),
        monthlyData: (j['monthlyData'] as List)
            .map((e) => MonthlyData.fromJson(e as Map<String, dynamic>))
            .toList(),
        recentTransactions:
            RecentTransactions.fromJson(j['recentTransactions'] as Map<String, dynamic>),
      );
}

class DashboardStats {
  final int totalUsers;
  final int totalScans;
  final int totalRedemptions;
  final int totalPointsInCirculation;
  final int pendingRedemptions;
  final int scansThisWeek;
  final int redemptionsThisWeek;
  final int newUsersThisWeek;

  DashboardStats({
    required this.totalUsers,
    required this.totalScans,
    required this.totalRedemptions,
    required this.totalPointsInCirculation,
    this.pendingRedemptions = 0,
    required this.scansThisWeek,
    required this.redemptionsThisWeek,
    required this.newUsersThisWeek,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> j) => DashboardStats(
        totalUsers: j['totalUsers'] as int,
        totalScans: j['totalScans'] as int,
        totalRedemptions: j['totalRedemptions'] as int,
        totalPointsInCirculation: j['totalPointsInCirculation'] as int,
        pendingRedemptions: (j['pendingRedemptions'] as num?)?.toInt() ?? 0,
        scansThisWeek: j['scansThisWeek'] as int,
        redemptionsThisWeek: j['redemptionsThisWeek'] as int,
        newUsersThisWeek: j['newUsersThisWeek'] as int,
      );
}

class MonthlyData {
  final String month;
  final int year;
  final int scans;
  final int redemptions;
  MonthlyData({required this.month, required this.year, required this.scans, required this.redemptions});
  factory MonthlyData.fromJson(Map<String, dynamic> j) => MonthlyData(
        month: j['month'] as String,
        year: j['year'] as int,
        scans: j['scans'] as int,
        redemptions: j['redemptions'] as int,
      );
}

class RecentTransactions {
  final List<Map<String, dynamic>> scans;
  final List<Map<String, dynamic>> redemptions;
  RecentTransactions({required this.scans, required this.redemptions});
  factory RecentTransactions.fromJson(Map<String, dynamic> j) => RecentTransactions(
        scans: List<Map<String, dynamic>>.from(j['scans'] as List),
        redemptions: List<Map<String, dynamic>>.from(j['redemptions'] as List),
      );
}
