/// API 基础路径
class ApiConstants {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8000',
  );

  static const String apiV1 = '$baseUrl/api/v1';

  /// 认证端点
  static const String login = '$apiV1/auth/login';
  static const String register = '$apiV1/auth/register';
  static const String guest = '$apiV1/auth/guest';
  static const String me = '$apiV1/auth/me';

  /// 会话端点
  static const String sessions = '$apiV1/sessions';
  static String sessionDetail(int id) => '$sessions/$id';
  static String submitSession(int id) => '$sessions/$id/submit';
  static String submitAnswers(int id) => '$sessions/$id/answers';
  static String sessionResult(int id) => '$sessions/$id/result';

  /// 问卷端点
  static const String questions = '$apiV1/questions';

  /// 历史端点
  static const String history = '$apiV1/history';
  static String sessionFollowup(int id) => '$history/$id/followup';
}
