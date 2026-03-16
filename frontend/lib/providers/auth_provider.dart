import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user.dart';
import '../core/network/api_client.dart';
import '../core/storage/hive_service.dart';
import '../core/constants/api_constants.dart';

/// 认证状态
enum AuthStatus { initial, authenticated, anonymous, unauthenticated }

/// 认证状态管理
class AuthNotifier extends StateNotifier<AuthState> {
  final ApiClient _apiClient;
  final HiveService _hiveService;

  AuthNotifier(this._apiClient, this._hiveService) : super(AuthState.initial()) {
    _init();
  }

  /// 初始化 - 检查本地 Token
  Future<void> _init() async {
    final token = _hiveService.getToken();
    final userId = _hiveService.getUserId();

    if (token != null && userId != null) {
      // 从本地加载用户信息
      state = AuthState.authenticated(
        User(
          id: userId,
          email: _hiveService.getToken() != null ? 'user@example.com' : null,
          is_anonymous: _hiveService.isAnonymous(),
          created_at: DateTime.now().toIso8601String(),
        ),
      );
    } else {
      state = AuthState.unauthenticated();
    }
  }

  /// 邮箱密码登录
  Future<bool> loginWithEmailAndPassword(String email, String password) async {
    try {
      state = AuthState.loading();

      final response = await _apiClient.post(
        ApiConstants.login,
        data: {'email': email, 'password': password},
      );

      final token = response.data['access_token'];
      final userData = response.data['user'];

      await _hiveService.saveToken(token);
      await _hiveService.saveUserInfo(userData['id'], userData['is_anonymous']);

      state = AuthState.authenticated(User.fromJson(userData));
      return true;
    } catch (e) {
      state = AuthState.error(e.toString());
      return false;
    }
  }

  /// 注册
  Future<bool> registerWithEmail(String email, String password) async {
    try {
      state = AuthState.loading();

      final response = await _apiClient.post(
        ApiConstants.register,
        data: {'email': email, 'password': password},
      );

      final token = response.data['access_token'];
      final userData = response.data['user'];

      await _hiveService.saveToken(token);
      await _hiveService.saveUserInfo(userData['id'], userData['is_anonymous']);

      state = AuthState.authenticated(User.fromJson(userData));
      return true;
    } catch (e) {
      state = AuthState.error(e.toString());
      return false;
    }
  }

  /// 匿名登录
  Future<bool> loginAsGuest() async {
    try {
      state = AuthState.loading();

      final response = await _apiClient.post(ApiConstants.guest);
      final token = response.data['access_token'];
      final userData = response.data['user'];

      await _hiveService.saveToken(token);
      await _hiveService.saveUserInfo(userData['id'], userData['is_anonymous']);

      state = AuthState.anonymous(User.fromJson(userData));
      return true;
    } catch (e) {
      state = AuthState.error(e.toString());
      return false;
    }
  }

  /// 退出登录
  Future<void> logout() async {
    await _hiveService.clearToken();
    state = AuthState.unauthenticated();
  }
}

/// 认证状态
class AuthState {
  final AuthStatus status;
  final User? user;
  final String? errorMessage;

  AuthState({
    required this.status,
    this.user,
    this.errorMessage,
  });

  factory AuthState.initial() => AuthState(status: AuthStatus.initial);
  factory AuthState.loading() => AuthState(status: AuthStatus.initial);
  factory AuthState.authenticated(User user) => AuthState(status: AuthStatus.authenticated, user: user);
  factory AuthState.anonymous(User user) => AuthState(status: AuthStatus.anonymous, user: user);
  factory AuthState.unauthenticated() => AuthState(status: AuthStatus.unauthenticated);
  factory AuthState.error(String message) => AuthState(status: AuthStatus.unauthenticated, errorMessage: message);

  bool get isLoading => status == AuthStatus.initial && user == null;
  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isAnonymous => status == AuthStatus.anonymous;
  bool get isLoggedIn => isAuthenticated || isAnonymous;
}

/// 认证 Provider
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final hiveService = HiveService();
  return AuthNotifier(apiClient, hiveService);
});
