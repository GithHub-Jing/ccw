import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/core.dart';
import 'models/models.dart';
import 'providers/auth_provider.dart';
import 'router/router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 初始化 Hive
  await HiveService.init();
  await HiveService().openBoxes();

  runApp(
    const ProviderScope(
      child: MeiApp(),
    ),
  );
}

/// 魅 App - 购买决策辅助工具
class MeiApp extends ConsumerWidget {
  const MeiApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: '魅 - 购买决策辅助工具',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: router,
    );
  }
}
