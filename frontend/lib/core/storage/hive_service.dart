import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Hive 本地存储服务
class HiveService {
  static const String _authBox = 'auth_box';
  static const String _draftBox = 'draft_box';
  static const String _configBox = 'config_box';

  static const String _accessTokenKey = 'access_token';
  static const String _userIdKey = 'user_id';
  static const String _isAnonymousKey = 'is_anonymous';

  late Box<String> _authBoxInstance;
  late Box<dynamic> _draftBoxInstance;
  late Box<dynamic> _configBoxInstance;

  /// 初始化 Hive
  static Future<void> init() async {
    await Hive.initFlutter();
    // 注册适配器（如果使用了自定义类型）
  }

  /// 打开 Box
  Future<void> openBoxes() async {
    _authBoxInstance = await Hive.openBox<String>(_authBox);
    _draftBoxInstance = await Hive.openBox<dynamic>(_draftBox);
    _configBoxInstance = await Hive.openBox<dynamic>(_configBox);
  }

  // ========== 认证相关 ==========

  /// 保存 Token
  Future<void> saveToken(String token) async {
    await _authBoxInstance.put(_accessTokenKey, token);
  }

  /// 获取 Token
  String? getToken() {
    return _authBoxInstance.get(_accessTokenKey);
  }

  /// 清除 Token
  Future<void> clearToken() async {
    await _authBoxInstance.delete(_accessTokenKey);
    await _authBoxInstance.delete(_userIdKey);
    await _authBoxInstance.delete(_isAnonymousKey);
  }

  /// 保存用户信息
  Future<void> saveUserInfo(int userId, bool isAnonymous) async {
    await _authBoxInstance.put(_userIdKey, userId);
    await _authBoxInstance.put(_isAnonymousKey, isAnonymous);
  }

  /// 获取用户 ID
  int? getUserId() {
    final id = _authBoxInstance.get(_userIdKey);
    return id != null ? int.tryParse(id.toString()) : null;
  }

  /// 是否匿名用户
  bool isAnonymous() {
    return _authBoxInstance.get(_isAnonymousKey, defaultValue: false) as bool;
  }

  // ========== 草稿相关 ==========

  /// 保存问卷草稿
  Future<void> saveDraft(String sessionId, Map<String, dynamic> answers) async {
    await _draftBoxInstance.put(sessionId, answers);
  }

  /// 获取问卷草稿
  Map<String, dynamic>? getDraft(String sessionId) {
    final data = _draftBoxInstance.get(sessionId);
    return data is Map ? Map<String, dynamic>.from(data) : null;
  }

  /// 删除草稿
  Future<void> deleteDraft(String sessionId) async {
    await _draftBoxInstance.delete(sessionId);
  }

  /// 获取所有草稿
  Map<String, dynamic> getAllDrafts() {
    return Map.from(_draftBoxInstance.toMap());
  }

  // ========== 配置相关 ==========

  /// 保存配置
  Future<void> saveConfig(String key, dynamic value) async {
    await _configBoxInstance.put(key, value);
  }

  /// 获取配置
  dynamic getConfig(String key) {
    return _configBoxInstance.get(key);
  }

  /// 清除所有数据（退出登录）
  Future<void> clearAll() async {
    await _authBoxInstance.clear();
    await _draftBoxInstance.clear();
    // 保留配置
  }
}
