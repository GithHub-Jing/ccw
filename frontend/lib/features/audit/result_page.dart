import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// 结果页 - "The Verdict"
class ResultPage extends ConsumerStatefulWidget {
  final int? sessionId;

  const ResultPage({super.key, this.sessionId});

  @override
  ConsumerState<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends ConsumerState<ResultPage> {
  @override
  Widget build(BuildContext context) {
    // 模拟评分结果（实际应从 API 获取）
    final rationalityIndex = 65;
    final recommendation = '推荐购买';

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 仪表盘
              _ScoreDial(score: rationalityIndex),
              const SizedBox(height: 32),

              // 购买建议 - 信号灯色
              _RecommendationCard(recommendation: recommendation),
              const SizedBox(height: 32),

              // 详细分值
              _ScoreDetails(),
              const SizedBox(height: 32),

              // 操作按钮
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => context.go('/history'),
                    icon: const Icon(Icons.history),
                    label: const Text('查看历史'),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: () => context.go('/'),
                    child: const Text('新的分析'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 分值仪表盘
class _ScoreDial extends StatelessWidget {
  final int score;

  const _ScoreDial({required this.score});

  @override
  Widget build(BuildContext context) {
    final color = _getScoreColor(score);

    return Container(
      width: 200,
      height: 200,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 8),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 20,
            spreadRadius: 10,
          ),
        ],
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '理性指数',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            Text(
              score.toString(),
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getScoreColor(int score) {
    if (score > 40) return Colors.green;
    if (score >= 10) return Colors.orange;
    if (score >= 0) return Colors.yellow;
    return Colors.red;
  }
}

/// 建议卡片 - 信号灯色
class _RecommendationCard extends StatelessWidget {
  final String recommendation;

  const _RecommendationCard({required this.recommendation});

  @override
  Widget build(BuildContext context) {
    final (icon, color) = _getRecommendationStyle(recommendation);

    return Card(
      color: color.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(width: 12),
            Text(
              recommendation,
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  (IconData, Color) _getRecommendationStyle(String recommendation) {
    switch (recommendation) {
      case '推荐购买':
        return (Icons.check_circle, Colors.green);
      case '建议等待':
        return (Icons.schedule, Colors.orange);
      case '建议寻找替代':
        return (Icons.search, Colors.yellow[700]!);
      case '不建议购买':
        return (Icons.cancel, Colors.red);
      default:
        return (Icons.info, Colors.blue);
    }
  }
}

/// 详细分值
class _ScoreDetails extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '各项指标',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            _ScoreRow(label: '魅值', value: 30, description: '诱惑程度'),
            _ScoreRow(label: '需求值', value: 85, description: '问题真实程度'),
            _ScoreRow(label: '使用值', value: 70, description: '使用频率'),
            _ScoreRow(label: '成本值', value: 20, description: '购买成本'),
            _ScoreRow(label: '替代值', value: 10, description: '替代难度'),
            _ScoreRow(label: '确定性', value: 75, description: '效果可靠度'),
          ],
        ),
      ),
    );
  }
}

class _ScoreRow extends StatelessWidget {
  final String label;
  final int value;
  final String description;

  const _ScoreRow({
    required this.label,
    required this.value,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LinearProgressIndicator(
                  value: value / 100,
                  backgroundColor: Colors.grey[300],
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF2C4C6B)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            value.toString(),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
