import 'dart:convert';
import 'package:dio/dio.dart';

/// Dio 拦截器 - 网络错误处理
class DioInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (options.method.toUpperCase() == 'POST' || options.method.toUpperCase() == 'PUT') {
      options.headers['Content-Type'] = 'application/json';
    }
    return handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    String errorMessage;

    switch (err.type) {
      case DioExceptionType.connectionTimeout:
        errorMessage = '连接超时，请检查网络';
        break;
      case DioExceptionType.sendTimeout:
        errorMessage = '发送超时，请稍后重试';
        break;
      case DioExceptionType.receiveTimeout:
        errorMessage = '接收超时，请稍后重试';
        break;
      case DioExceptionType.badResponse:
        try {
          final data = err.response?.data;
          if (data is Map) {
            errorMessage = data['detail'] ??
                data['message'] ??
                data['error'] ??
                '请求失败';
          } else {
            errorMessage = '请求失败: ${err.response?.statusCode}';
          }
        } catch (_) {
          errorMessage = '请求失败: ${err.response?.statusCode}';
        }
        break;
      case DioExceptionType.cancel:
        errorMessage = '请求已取消';
        break;
      case DioExceptionType.connectionError:
        errorMessage = '网络错误，请检查网络连接';
        break;
      case DioExceptionType.badCertificate:
        errorMessage = '证书错误';
        break;
      case DioExceptionType.unknown:
        errorMessage = '未知错误: ${err.message}';
        break;
    }

    return handler.next(DioException(
      requestOptions: err.requestOptions,
      response: err.response,
      type: err.type,
      error: errorMessage,
    ));
  }
}
