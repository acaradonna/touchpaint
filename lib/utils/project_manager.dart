import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import '../models/project_data.dart';
import '../models/layer.dart';

class ProjectManager {
  static Future<Directory> get _projectDirectory async {
    final appDir = await getApplicationDocumentsDirectory();
    final projectDir = Directory('${appDir.path}/projects');
    if (!await projectDir.exists()) {
      await projectDir.create(recursive: true);
    }
    return projectDir;
  }

  static Future<List<ProjectData>> listProjects() async {
    try {
      final dir = await _projectDirectory;
      final List<ProjectData> projects = [];
      
      await for (final entity in dir.list()) {
        if (entity is File && entity.path.endsWith('.json')) {
          try {
            final content = await entity.readAsString();
            final json = jsonDecode(content);
            // Optimize: Maybe don't load full layers for list?
            // For now, load everything.
            projects.add(ProjectData.fromJson(json));
          } catch (e) {
            debugPrint('Error loading project ${entity.path}: $e');
          }
        }
      }
      
      // Sort by updated recently
      projects.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return projects;
    } catch (e) {
      debugPrint('Error listing projects: $e');
      return [];
    }
  }

  static Future<ProjectData> createNewProject({String name = 'Untitled'}) async {
    final newProject = ProjectData(
      id: const Uuid().v4(),
      name: name,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      layers: [VectorLayer(name: 'Layer 1')],
    );
    
    await saveProject(newProject);
    return newProject;
  }

  static Future<void> saveProject(ProjectData project) async {
    try {
      final dir = await _projectDirectory;
      final file = File('${dir.path}/${project.id}.json');
      
      final updatedProject = ProjectData(
        id: project.id,
        name: project.name,
        createdAt: project.createdAt,
        updatedAt: DateTime.now(),
        layers: project.layers,
        width: project.width,
        height: project.height,
      );
      
      await file.writeAsString(jsonEncode(updatedProject.toJson()));
    } catch (e) {
      debugPrint('Error saving project: $e');
      rethrow;
    }
  }
  
  static Future<void> deleteProject(String id) async {
    try {
      final dir = await _projectDirectory;
      final file = File('${dir.path}/$id.json');
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      debugPrint('Error deleting project: $e');
    }
  }
}

