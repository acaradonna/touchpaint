import 'package:json_annotation/json_annotation.dart';
import 'dart:ui';
import 'package:uuid/uuid.dart';
import 'brush.dart';

part 'stroke.g.dart';

// Custom converter for Offset
class OffsetConverter implements JsonConverter<Offset, Map<String, dynamic>> {
  const OffsetConverter();

  @override
  Offset fromJson(Map<String, dynamic> json) {
    return Offset(json['dx'] as double, json['dy'] as double);
  }

  @override
  Map<String, dynamic> toJson(Offset object) {
    return {'dx': object.dx, 'dy': object.dy};
  }
}

// Custom converter for Color
class ColorConverter implements JsonConverter<Color, int> {
  const ColorConverter();

  @override
  Color fromJson(int json) => Color(json);

  @override
  int toJson(Color object) => object.value;
}

@JsonSerializable(explicitToJson: true)
class StrokePoint {
  @OffsetConverter()
  final Offset point;
  final double pressure;
  final DateTime timestamp;

  const StrokePoint({
    required this.point,
    this.pressure = 1.0,
    required this.timestamp,
  });

  factory StrokePoint.fromJson(Map<String, dynamic> json) => _$StrokePointFromJson(json);
  Map<String, dynamic> toJson() => _$StrokePointToJson(this);
}

@JsonSerializable(explicitToJson: true)
class Stroke {
  final String id;
  final List<StrokePoint> points;
  @ColorConverter()
  final Color color;
  final Brush brush;
  final bool isCompleted;

  Stroke({
    String? id,
    required this.points,
    required this.color,
    required this.brush,
    this.isCompleted = false,
  }) : id = id ?? const Uuid().v4();

  factory Stroke.fromJson(Map<String, dynamic> json) => _$StrokeFromJson(json);
  Map<String, dynamic> toJson() => _$StrokeToJson(this);

  double get strokeWidth => brush.size;

  Stroke copyWith({
    String? id,
    List<StrokePoint>? points,
    Color? color,
    Brush? brush,
    bool? isCompleted,
  }) {
    return Stroke(
      id: id ?? this.id,
      points: points ?? this.points,
      color: color ?? this.color,
      brush: brush ?? this.brush,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
