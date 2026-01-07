// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stroke.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StrokePoint _$StrokePointFromJson(Map<String, dynamic> json) => StrokePoint(
      point: const OffsetConverter()
          .fromJson(json['point'] as Map<String, dynamic>),
      pressure: (json['pressure'] as num?)?.toDouble() ?? 1.0,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );

Map<String, dynamic> _$StrokePointToJson(StrokePoint instance) =>
    <String, dynamic>{
      'point': const OffsetConverter().toJson(instance.point),
      'pressure': instance.pressure,
      'timestamp': instance.timestamp.toIso8601String(),
    };

Stroke _$StrokeFromJson(Map<String, dynamic> json) => Stroke(
      id: json['id'] as String?,
      points: (json['points'] as List<dynamic>)
          .map((e) => StrokePoint.fromJson(e as Map<String, dynamic>))
          .toList(),
      color: const ColorConverter().fromJson((json['color'] as num).toInt()),
      brush: Brush.fromJson(json['brush'] as Map<String, dynamic>),
      isCompleted: json['isCompleted'] as bool? ?? false,
    );

Map<String, dynamic> _$StrokeToJson(Stroke instance) => <String, dynamic>{
      'id': instance.id,
      'points': instance.points.map((e) => e.toJson()).toList(),
      'color': const ColorConverter().toJson(instance.color),
      'brush': instance.brush.toJson(),
      'isCompleted': instance.isCompleted,
    };
