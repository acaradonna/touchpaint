// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'layer.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Layer _$LayerFromJson(Map<String, dynamic> json) => Layer(
      id: json['id'] as String,
      name: json['name'] as String,
      isVisible: json['isVisible'] as bool? ?? true,
      opacity: (json['opacity'] as num?)?.toDouble() ?? 1.0,
      blendMode: $enumDecodeNullable(_$BlendModeEnumMap, json['blendMode']) ??
          BlendMode.srcOver,
      isClippingMask: json['isClippingMask'] as bool? ?? false,
      offset: json['offset'] == null
          ? Offset.zero
          : const OffsetConverter()
              .fromJson(json['offset'] as Map<String, dynamic>),
      scale: (json['scale'] as num?)?.toDouble() ?? 1.0,
      rotation: (json['rotation'] as num?)?.toDouble() ?? 0.0,
      type: $enumDecode(_$LayerTypeEnumMap, json['type']),
    );

Map<String, dynamic> _$LayerToJson(Layer instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'isVisible': instance.isVisible,
      'opacity': instance.opacity,
      'blendMode': _$BlendModeEnumMap[instance.blendMode]!,
      'isClippingMask': instance.isClippingMask,
      'type': _$LayerTypeEnumMap[instance.type]!,
      'offset': const OffsetConverter().toJson(instance.offset),
      'scale': instance.scale,
      'rotation': instance.rotation,
    };

const _$BlendModeEnumMap = {
  BlendMode.clear: 'clear',
  BlendMode.src: 'src',
  BlendMode.dst: 'dst',
  BlendMode.srcOver: 'srcOver',
  BlendMode.dstOver: 'dstOver',
  BlendMode.srcIn: 'srcIn',
  BlendMode.dstIn: 'dstIn',
  BlendMode.srcOut: 'srcOut',
  BlendMode.dstOut: 'dstOut',
  BlendMode.srcATop: 'srcATop',
  BlendMode.dstATop: 'dstATop',
  BlendMode.xor: 'xor',
  BlendMode.plus: 'plus',
  BlendMode.modulate: 'modulate',
  BlendMode.screen: 'screen',
  BlendMode.overlay: 'overlay',
  BlendMode.darken: 'darken',
  BlendMode.lighten: 'lighten',
  BlendMode.colorDodge: 'colorDodge',
  BlendMode.colorBurn: 'colorBurn',
  BlendMode.hardLight: 'hardLight',
  BlendMode.softLight: 'softLight',
  BlendMode.difference: 'difference',
  BlendMode.exclusion: 'exclusion',
  BlendMode.multiply: 'multiply',
  BlendMode.hue: 'hue',
  BlendMode.saturation: 'saturation',
  BlendMode.color: 'color',
  BlendMode.luminosity: 'luminosity',
};

const _$LayerTypeEnumMap = {
  LayerType.vector: 'vector',
  LayerType.bitmap: 'bitmap',
};

VectorLayer _$VectorLayerFromJson(Map<String, dynamic> json) => VectorLayer(
      id: json['id'] as String?,
      name: json['name'] as String,
      isVisible: json['isVisible'] as bool? ?? true,
      opacity: (json['opacity'] as num?)?.toDouble() ?? 1.0,
      blendMode: $enumDecodeNullable(_$BlendModeEnumMap, json['blendMode']) ??
          BlendMode.srcOver,
      isClippingMask: json['isClippingMask'] as bool? ?? false,
      offset: json['offset'] == null
          ? Offset.zero
          : const OffsetConverter()
              .fromJson(json['offset'] as Map<String, dynamic>),
      scale: (json['scale'] as num?)?.toDouble() ?? 1.0,
      rotation: (json['rotation'] as num?)?.toDouble() ?? 0.0,
      strokes: (json['strokes'] as List<dynamic>?)
              ?.map((e) => Stroke.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$VectorLayerToJson(VectorLayer instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'isVisible': instance.isVisible,
      'opacity': instance.opacity,
      'blendMode': _$BlendModeEnumMap[instance.blendMode]!,
      'isClippingMask': instance.isClippingMask,
      'offset': const OffsetConverter().toJson(instance.offset),
      'scale': instance.scale,
      'rotation': instance.rotation,
      'strokes': instance.strokes.map((e) => e.toJson()).toList(),
    };
