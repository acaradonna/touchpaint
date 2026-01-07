import 'package:json_annotation/json_annotation.dart';
import 'layer.dart';

part 'project_data.g.dart';

@JsonSerializable(explicitToJson: true)
class ProjectData {
  final String id;
  final String name;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<Layer> layers;
  final double width;
  final double height;

  ProjectData({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
    required this.layers,
    this.width = 2000,
    this.height = 2000,
  });

  factory ProjectData.fromJson(Map<String, dynamic> json) => _$ProjectDataFromJson(json);
  Map<String, dynamic> toJson() => _$ProjectDataToJson(this);
}

