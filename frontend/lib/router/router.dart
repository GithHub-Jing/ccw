import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../features/auth/login_page.dart';
import '../features/home/home_page.dart';
import '../features/audit/audit_flow_page.dart';
import '../features/audit/result_page.dart';
import '../features/history/history_page.dart';
import '../features/profile/profile_page.dart';

/// 路由配置
final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      if (!authState.isLoggedIn && state.matchedLocation != '/') {
        return '/';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/audit/flow',
        name: 'audit_flow',
        builder: (context, state) {
          final sessionId = state.uri.queryParameters['session_id'];
          return AuditFlowPage(sessionId: sessionId);
        },
      ),
      GoRoute(
        path: '/audit/result/:id',
        name: 'result',
        builder: (context, state) {
          final sessionId = int.tryParse(state.pathParameters['id'] ?? '');
          return ResultPage(sessionId: sessionId);
        },
      ),
      GoRoute(
        path: '/history',
        name: 'history',
        builder: (context, state) => const HistoryPage(),
      ),
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (context, state) => const ProfilePage(),
      ),
    ],
  );
});
