import 'package:json_annotation/json_annotation.dart';

part 'score_result.g.dart';

@JsonSerializable()
class ScoreResult {
  final int id;
  final int session_id;
  final int mei_score;
  final int need_score;
  final int use_score;
  final int cost_score;
  final int alternative_score;
  final int certainty_score;
  final int rationality_index;
  final String recommendation;
  final String created_at;

  ScoreResult({
    required this.id,
    required this.session_id,
    required this.mei_score,
    required this.need_score,
    required this.use_score,
    required this.cost_score,
    required this.alternative_score,
    required this.certainty_score,
    required this.rationality_index,
    required this.recommendation,
    required this.created_at,
  });

  factory ScoreResult.fromJson(Map<String, dynamic> json) => _$ScoreResultFromJson(json);
  Map<String, dynamic> toJson() => _$ScoreResultToJson(this);
}
