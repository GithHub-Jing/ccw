import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';

/// 个人中心页
class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('个人中心'),
      ),
      body: authState.user != null
          ? ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _UserHeader(user: authState.user!),
                const SizedBox(height: 24),
                _MenuItem(
                  icon: Icons.history,
                  title: '历史记录',
                  onTap: () => context.push('/history'),
                ),
                const Divider(),
                _MenuItem(
                  icon: Icons.settings,
                  title: '设置',
                  onTap: () {},
                ),
                const Divider(),
                _MenuItem(
                  icon: Icons.info,
                  title: '关于',
                  onTap: () {},
                ),
                const SizedBox(height: 24),
                if (!authState.isAnonymous)
                  _MenuItem(
                    icon: Icons.logout,
                    title: '退出登录',
                    onTap: () => _logout(ref, context),
                    color: Colors.red,
                  ),
              ],
            )
          : const Center(child: CircularProgressIndicator()),
    );
  }

  void _logout(WidgetRef ref, BuildContext context) {
    ref.read(authProvider.notifier).logout();
    context.go('/');
  }
}

class _UserHeader extends StatelessWidget {
  final dynamic user;

  const _UserHeader({required this.user});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: const Color(0xFF2C4C6B),
              child: Text(
                user.email?.substring(0, 1).toUpperCase() ?? '?',
                style: const TextStyle(fontSize: 32, color: Colors.white),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              user.email ?? '匿名用户',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (user.is_anonymous == true)
              Container(
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  '匿名用户',
                  style: TextStyle(color: Colors.orange, fontSize: 12),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color? color;

  const _MenuItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(
        title,
        style: color != null ? TextStyle(color: color) : null,
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
