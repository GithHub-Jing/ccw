import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../models/question.dart';
import '../../core/constants/api_constants.dart';

/// 问卷流程页 - "The Reflection"
class AuditFlowPage extends StatefulWidget {
  final String? sessionId;

  const AuditFlowPage({super.key, this.sessionId});

  @override
  State<AuditFlowPage> createState() => _AuditFlowPageState();
}

class _AuditFlowPageState extends State<AuditFlowPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // 预定义问题
  final List<Question> _questions = [
    Question(
      id: 'mei_1',
      text: '为什么想买这个商品?',
      type: 'choice',
      options: ['解决实际问题', '看到广告/推荐', '一时冲动', '别人都有'],
      weight: 1.0,
      category: 'mei',
    ),
    Question(
      id: 'mei_2',
      text: '购买欲望有多强?',
      type: 'slider',
      min_value: 1,
      max_value: 100,
      weight: 1.0,
      category: 'mei',
    ),
    Question(
      id: 'need_1',
      text: '这个问题出现的频率是?',
      type: 'choice',
      options: ['每天都会遇到', '每周几次', '偶尔遇到', '很少遇到'],
      weight: 1.0,
      category: 'need',
    ),
    Question(
      id: 'need_2',
      text: '这个问题对你影响有多大?',
      type: 'slider',
      min_value: 1,
      max_value: 100,
      weight: 1.0,
      category: 'need',
    ),
    Question(
      id: 'use_1',
      text: '预计使用频率是?',
      type: 'choice',
      options: ['每天使用', '每周使用', '偶尔使用', '很少使用'],
      weight: 1.0,
      category: 'use',
    ),
    Question(
      id: 'cost_1',
      text: '价格占你月收入的比例?',
      type: 'choice',
      options: ['< 5%', '5-10%', '10-20%', '> 20%'],
      weight: 1.0,
      category: 'cost',
    ),
    Question(
      id: 'cost_2',
      text: '除了价格，还需要其他投入吗?',
      type: 'choice',
      options: ['不需要', '需要少量投入', '需要较多投入', '需要大量投入'],
      weight: 0.8,
      category: 'cost',
    ),
    Question(
      id: 'alternative_1',
      text: '能否用其他方式解决同样的问题?',
      type: 'choice',
      options: ['完全不能', '很难替代', '部分可以替代', '容易替代'],
      weight: 1.0,
      category: 'alternative',
    ),
    Question(
      id: 'certainty_1',
      text: '这个商品的效果有多可靠?',
      type: 'slider',
      min_value: 1,
      max_value: 100,
      weight: 1.0,
      category: 'certainty',
    ),
  ];

  final Map<String, dynamic> _answers = {};

  String? getCategoryLabel(String category) {
    switch (category) {
      case 'mei':
        return '诱惑评估';
      case 'need':
        return '需求分析';
      case 'use':
        return '使用频率';
      case 'cost':
        return '成本考量';
      case 'alternative':
        return '替代方案';
      case 'certainty':
        return '效果确定性';
      default:
        return '';
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int page) {
    setState(() {
      _currentPage = page;
    });
  }

  void _submit() {
    // TODO: 提交答案和计算评分
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final question = _questions[_currentPage];
    final progress = (_currentPage + 1) / _questions.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(getCategoryLabel(question.category) ?? '问卷'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          // 进度条
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.grey[300],
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF2C4C6B)),
                ),
                const SizedBox(height: 8),
                Text(
                  '${_currentPage + 1} / ${_questions.length}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),

          // 问卷内容
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: _questions.length,
              onPageChanged: _onPageChanged,
              itemBuilder: (context, index) {
                final q = _questions[index];
                return _QuestionCard(
                  question: q,
                  onAnswer: (answer) {
                    _answers[q.id] = answer;
                  },
                );
              },
            ),
          ),

          // 底部导航
          Container(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                if (_currentPage > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        _pageController.previousPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      },
                      child: const Text('上一步'),
                    ),
                  ),
                if (_currentPage > 0) const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _currentPage < _questions.length - 1
                        ? () {
                            _pageController.nextPage(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                            );
                          }
                        : _submit,
                    child: Text(_currentPage < _questions.length - 1 ? '下一步' : '提交分析'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 单题卡片
class _QuestionCard extends StatefulWidget {
  final Question question;
  final Function(dynamic) onAnswer;

  const _QuestionCard({
    required this.question,
    required this.onAnswer,
  });

  @override
  State<_QuestionCard> createState() => _QuestionCardState();
}

class _QuestionCardState extends State<_QuestionCard> {
  dynamic _selectedAnswer;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  widget.question.text,
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                        color: const Color(0xFF1A1A1A),
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 48),
                if (widget.question.type == 'choice')
                  ...widget.question.options!.map((option) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _selectedAnswer = option;
                          });
                          widget.onAnswer(option);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _selectedAnswer == option
                              ? const Color(0xFF2C4C6B)
                              : Colors.grey[200],
                          foregroundColor: _selectedAnswer == option
                              ? Colors.white
                              : const Color(0xFF1A1A1A),
                        ),
                        child: Text(option),
                      ),
                    );
                  })
                else if (widget.question.type == 'slider')
                  _SliderQuestion(
                    min: widget.question.min_value ?? 1,
                    max: widget.question.max_value ?? 100,
                    onChange: (value) {
                      setState(() {
                        _selectedAnswer = value;
                      });
                      widget.onAnswer(value);
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SliderQuestion extends StatefulWidget {
  final int min;
  final int max;
  final Function(int) onChange;

  const _SliderQuestion({
    required this.min,
    required this.max,
    required this.onChange,
  });

  @override
  State<_SliderQuestion> createState() => _SliderQuestionState();
}

class _SliderQuestionState extends State<_SliderQuestion> {
  double _value = 50;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          _value.toInt().toString(),
          style: Theme.of(context).textTheme.displayLarge?.copyWith(
                color: const Color(0xFF2C4C6B),
                fontWeight: FontWeight.bold,
              ),
        ),
        Slider(
          value: _value,
          min: widget.min.toDouble(),
          max: widget.max.toDouble(),
          divisions: (widget.max - widget.min),
          onChanged: (value) {
            setState(() {
              _value = value;
            });
            widget.onChange(value.toInt());
          },
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(widget.min.toString()),
            Text((widget.min + (widget.max - widget.min) ~/ 2).toString()),
            Text(widget.max.toString()),
          ],
        ),
      ],
    );
  }
}
