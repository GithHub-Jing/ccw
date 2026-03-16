import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';

/// 首页 - 极简输入框 + 近期决策缩略图
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  late final TextEditingController _productController;
  late final TextEditingController _categoryController;
  late final TextEditingController _priceController;

  @override
  void initState() {
    super.initState();
    _productController = TextEditingController();
    _categoryController = TextEditingController();
    _priceController = TextEditingController();
  }

  @override
  void dispose() {
    _productController.dispose();
    _categoryController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFFF5F7FA),
              const Color(0xFFE8EEF4).withOpacity(0.5),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 顶部导航
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '魅',
                      style: Theme.of(context).textTheme.displayMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.primary,
                          ),
                    ),
                    Row(
                      children: [
                        if (authState.isLoggedIn) ...[
                          IconButton(
                            icon: const Icon(Icons.history),
                            onPressed: () => context.push('/history'),
                          ),
                          IconButton(
                            icon: const Icon(Icons.person),
                            onPressed: () => context.push('/profile'),
                          ),
                        ] else
                          TextButton(
                            onPressed: () => context.push('/login'),
                            child: const Text('登录'),
                          ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 48),

                // 核心输入区 "The Pause"
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '我想买...',
                          style: Theme.of(context).textTheme.displayLarge?.copyWith(
                                color: colorScheme.onSurface,
                              ),
                        ),
                        const SizedBox(height: 32),
                        Hero(
                          tag: 'product_input',
                          child: Container(
                            constraints: const BoxConstraints(maxWidth: 600),
                            child: TextField(
                              controller: _productController,
                              decoration: InputDecoration(
                                hintText: '输入你想购买的商品',
                                filled: true,
                                fillColor: colorScheme.surface,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 20,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide.none,
                                ),
                                suffixIcon: IconButton(
                                  icon: const Icon(Icons.arrow_forward),
                                  onPressed: () => _startAudit(
                                    context,
                                    _productController.text,
                                    _categoryController.text,
                                    _priceController.text,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _categoryController,
                                decoration: InputDecoration(
                                  hintText: '类别（可选）',
                                  filled: true,
                                  fillColor: colorScheme.surface,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 16,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                controller: _priceController,
                                decoration: InputDecoration(
                                  hintText: '价格（可选）',
                                  filled: true,
                                  fillColor: colorScheme.surface,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 16,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                                keyboardType: TextInputType.number,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: () => _startAudit(
                            context,
                            _productController.text,
                            _categoryController.text,
                            _priceController.text,
                          ),
                          icon: const Icon(Icons.analytics),
                          label: const Text('开始理性分析'),
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size.fromHeight(54),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // 近期决策缩略
                if (authState.isLoggedIn) ...[
                  const Divider(),
                  Text(
                    '近期决策',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 80,
                    decoration: BoxDecoration(
                      color: colorScheme.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        '暂无历史记录',
                        style: TextStyle(color: colorScheme.onSurfaceVariant),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _startAudit(
    BuildContext context,
    String productName,
    String category,
    String price,
  ) {
    if (productName.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请输入商品名称')),
      );
      return;
    }
    // TODO: 创建会话并进入问卷流程
    context.push('/audit/flow', queryParameters: {
      'product_name': productName,
      if (category.isNotEmpty) 'category': category,
      if (price.isNotEmpty) 'price': price,
    });
  }
}
