import 'package:json_annotation/json_annotation.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

part 'brush.g.dart';

enum BrushType {
  hard,
  soft,
  textured,
}

@JsonSerializable()
class Brush {
  final String id;
  final String name;
  final BrushType type;
  final double spacing; 
  final double opacity;
  final double size;
  final double stabilization; 
  final String? texturePath; 

  const Brush({
    required this.id,
    required this.name,
    required this.type,
    this.spacing = 0.1,
    this.opacity = 1.0,
    this.size = 10.0,
    this.stabilization = 0.0,
    this.texturePath,
  });

  factory Brush.fromJson(Map<String, dynamic> json) => _$BrushFromJson(json);
  Map<String, dynamic> toJson() => _$BrushToJson(this);

  // Predefined Brushes
  static const defaultHard = Brush(
    id: 'hard_round',
    name: 'Hard Round',
    type: BrushType.hard,
    spacing: 0.01,
    stabilization: 0.0,
  );

  static const defaultSoft = Brush(
    id: 'soft_round',
    name: 'Soft Round',
    type: BrushType.soft,
    spacing: 0.05,
    stabilization: 0.0,
  );

  static const defaultStreamline = Brush(
    id: 'streamline_hard',
    name: 'Streamline',
    type: BrushType.hard,
    spacing: 0.01,
    stabilization: 0.8,
  );

  Brush copyWith({
    String? name,
    BrushType? type,
    double? spacing,
    double? opacity,
    double? size,
    double? stabilization,
    String? texturePath,
  }) {
    return Brush(
      id: id,
      name: name ?? this.name,
      type: type ?? this.type,
      spacing: spacing ?? this.spacing,
      opacity: opacity ?? this.opacity,
      size: size ?? this.size,
      stabilization: stabilization ?? this.stabilization,
      texturePath: texturePath ?? this.texturePath,
    );
  }
}
