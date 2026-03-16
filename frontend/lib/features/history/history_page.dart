import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// 历史记录页
class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('历史记录'),
      ),
      body: const Center(
        child: Text('历史记录 - 开发中'),
      ),
    );
  }
}
