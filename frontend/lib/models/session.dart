import 'package:json_annotation/json_annotation.dart';
import 'score_result.dart';

part 'session.g.dart';

@JsonSerializable()
class Session {
  final int id;
  final String product_name;
  final String? category;
  final double? price;
  final String status;
  final String created_at;
  final ScoreResult? score_result;

  Session({
    required this.id,
    required this.product_name,
    this.category,
    this.price,
    required this.status,
    required this.created_at,
    this.score_result,
  });

  factory Session.fromJson(Map<String, dynamic> json) => _$SessionFromJson(json);
  Map<String, dynamic> toJson() => _$SessionToJson(this);
}

@JsonSerializable()
class SessionCreate {
  final String product_name;
  final String? category;
  final double? price;

  SessionCreate({
    required this.product_name,
    this.category,
    this.price,
  });

  Map<String, dynamic> toJson() => _$SessionCreateToJson(this);
}
