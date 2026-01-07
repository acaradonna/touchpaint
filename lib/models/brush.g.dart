// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'brush.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Brush _$BrushFromJson(Map<String, dynamic> json) => Brush(
      id: json['id'] as String,
      name: json['name'] as String,
      type: $enumDecode(_$BrushTypeEnumMap, json['type']),
      spacing: (json['spacing'] as num?)?.toDouble() ?? 0.1,
      opacity: (json['opacity'] as num?)?.toDouble() ?? 1.0,
      size: (json['size'] as num?)?.toDouble() ?? 10.0,
      stabilization: (json['stabilization'] as num?)?.toDouble() ?? 0.0,
      texturePath: json['texturePath'] as String?,
    );

Map<String, dynamic> _$BrushToJson(Brush instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'type': _$BrushTypeEnumMap[instance.type]!,
      'spacing': instance.spacing,
      'opacity': instance.opacity,
      'size': instance.size,
      'stabilization': instance.stabilization,
      'texturePath': instance.texturePath,
    };

const _$BrushTypeEnumMap = {
  BrushType.hard: 'hard',
  BrushType.soft: 'soft',
  BrushType.textured: 'textured',
};
