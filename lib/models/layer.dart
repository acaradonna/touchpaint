import 'package:json_annotation/json_annotation.dart';
import 'dart:ui';
import 'package:uuid/uuid.dart';
import 'stroke.dart';

part 'layer.g.dart';

enum LayerType {
  vector,
  bitmap,
}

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

// Custom converter for BlendMode
// JSON serializable supports enums but might need help if we want simple strings or indices.
// Default is strings which is fine.

@JsonSerializable(explicitToJson: true)
class Layer {
  final String id;
  final String name;
  final bool isVisible;
  final double opacity;
  final BlendMode blendMode;
  final bool isClippingMask;
  final LayerType type;

  @OffsetConverter()
  final Offset offset;
  final double scale;
  final double rotation;

  const Layer({
    required this.id,
    required this.name,
    this.isVisible = true,
    this.opacity = 1.0,
    this.blendMode = BlendMode.srcOver,
    this.isClippingMask = false,
    this.offset = Offset.zero,
    this.scale = 1.0,
    this.rotation = 0.0,
    required this.type,
  });

  factory Layer.fromJson(Map<String, dynamic> json) {
    if (json['type'] == 'vector') {
      return VectorLayer.fromJson(json);
    }
    // Fallback or handle bitmap
    return _$LayerFromJson(json);
  }

  Map<String, dynamic> toJson() => _$LayerToJson(this);

  Layer copyWith({
    String? name,
    bool? isVisible,
    double? opacity,
    BlendMode? blendMode,
    bool? isClippingMask,
    Offset? offset,
    double? scale,
    double? rotation,
  }) {
    // Abstract copyWith not easily implementable without knowing subclass
    throw UnimplementedError();
  }
}

@JsonSerializable(explicitToJson: true)
class VectorLayer extends Layer {
  final List<Stroke> strokes;

  VectorLayer({
    String? id,
    required String name,
    bool isVisible = true,
    double opacity = 1.0,
    BlendMode blendMode = BlendMode.srcOver,
    bool isClippingMask = false,
    Offset offset = Offset.zero,
    double scale = 1.0,
    double rotation = 0.0,
    this.strokes = const [],
  }) : super(
          id: id ?? const Uuid().v4(),
          name: name,
          isVisible: isVisible,
          opacity: opacity,
          blendMode: blendMode,
          isClippingMask: isClippingMask,
          offset: offset,
          scale: scale,
          rotation: rotation,
          type: LayerType.vector,
        );

  factory VectorLayer.fromJson(Map<String, dynamic> json) => _$VectorLayerFromJson(json);
  @override
  Map<String, dynamic> toJson() => _$VectorLayerToJson(this);

  @override
  VectorLayer copyWith({
    String? name,
    bool? isVisible,
    double? opacity,
    BlendMode? blendMode,
    bool? isClippingMask,
    Offset? offset,
    double? scale,
    double? rotation,
    List<Stroke>? strokes,
  }) {
    return VectorLayer(
      id: id,
      name: name ?? this.name,
      isVisible: isVisible ?? this.isVisible,
      opacity: opacity ?? this.opacity,
      blendMode: blendMode ?? this.blendMode,
      isClippingMask: isClippingMask ?? this.isClippingMask,
      offset: offset ?? this.offset,
      scale: scale ?? this.scale,
      rotation: rotation ?? this.rotation,
      strokes: strokes ?? this.strokes,
    );
  }
}
