import 'package:json_annotation/json_annotation.dart';

part 'question.g.dart';

@JsonSerializable()
class Question {
  final String id;
  final String text;
  final String type;
  final List<String>? options;
  final int? min_value;
  final int? max_value;
  final double weight;
  final String category;

  Question({
    required this.id,
    required this.text,
    required this.type,
    this.options,
    this.min_value,
    this.max_value,
    required this.weight,
    required this.category,
  });

  factory Question.fromJson(Map<String, dynamic> json) => _$QuestionFromJson(json);
  Map<String, dynamic> toJson() => _$QuestionToJson(this);
}

@JsonSerializable()
class AnswerSubmit {
  final String question_id;
  final int? answer_value;
  final String? answer_text;

  AnswerSubmit({
    required this.question_id,
    this.answer_value,
    this.answer_text,
  });

  Map<String, dynamic> toJson() => _$AnswerSubmitToJson(this);
}

@JsonSerializable()
class AnswersSubmit {
  final List<AnswerSubmit> answers;

  AnswersSubmit({required this.answers});

  Map<String, dynamic> toJson() => _$AnswersSubmitToJson(this);
}
