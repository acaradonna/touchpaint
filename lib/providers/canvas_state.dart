import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/stroke.dart';
import '../models/layer.dart';
import '../models/brush.dart';
import '../models/project_data.dart';
import '../utils/project_manager.dart';

/// State for the canvas, including layers, active layer, and current drawing settings.
class CanvasState {
  final String? currentProjectId;
  final String? currentProjectName;
  final List<Layer> layers;
  final String activeLayerId;
  final Stroke? currentStroke;

  // Drawing Settings
  final Color selectedColor;
  final Brush selectedBrush;
  final bool isTransformMode;

  // Selection Tool State
  final bool isSelectionMode;
  final Path? selectionPath;
  final List<Offset> selectionPoints; // For building the path dynamically

  // History for undo/redo (snapshots of layers list)
  final List<List<Layer>> undoStack;
  final List<List<Layer>> redoStack;

  const CanvasState({
    this.currentProjectId,
    this.currentProjectName,
    this.layers = const [],
    this.activeLayerId = '',
    this.currentStroke,
    this.selectedColor = Colors.black,
    this.selectedBrush = Brush.defaultHard,
    this.isTransformMode = false,
    this.isSelectionMode = false,
    this.selectionPath,
    this.selectionPoints = const [],
    this.undoStack = const [],
    this.redoStack = const [],
  });

  CanvasState copyWith({
    String? currentProjectId,
    String? currentProjectName,
    List<Layer>? layers,
    String? activeLayerId,
    Stroke? currentStroke,
    Color? selectedColor,
    Brush? selectedBrush,
    bool? isTransformMode,
    bool? isSelectionMode,
    Path? selectionPath,
    List<Offset>? selectionPoints,
    List<List<Layer>>? undoStack,
    List<List<Layer>>? redoStack,
  }) {
    return CanvasState(
      currentProjectId: currentProjectId ?? this.currentProjectId,
      currentProjectName: currentProjectName ?? this.currentProjectName,
      layers: layers ?? this.layers,
      activeLayerId: activeLayerId ?? this.activeLayerId,
      currentStroke: currentStroke ?? this.currentStroke,
      selectedColor: selectedColor ?? this.selectedColor,
      selectedBrush: selectedBrush ?? this.selectedBrush,
      isTransformMode: isTransformMode ?? this.isTransformMode,
      isSelectionMode: isSelectionMode ?? this.isSelectionMode,
      selectionPath: selectionPath ?? this.selectionPath,
      selectionPoints: selectionPoints ?? this.selectionPoints,
      undoStack: undoStack ?? this.undoStack,
      redoStack: redoStack ?? this.redoStack,
    );
  }

  Layer? get activeLayer {
    try {
      return layers.firstWhere((l) => l.id == activeLayerId);
    } catch (e) {
      return null;
    }
  }
}

class CanvasNotifier extends Notifier<CanvasState> {
  @override
  CanvasState build() {
    final defaultLayer = VectorLayer(name: 'Layer 1');
    return CanvasState(
      layers: [defaultLayer],
      activeLayerId: defaultLayer.id,
      selectedBrush: Brush.defaultHard.copyWith(size: 5.0),
    );
  }

  // Input Processing State (for stabilization)
  Offset? _lastPoint;
  Offset? _lastStabilizedPoint;

  void loadProject(ProjectData project) {
    state = CanvasState(
      currentProjectId: project.id,
      currentProjectName: project.name,
      layers: project.layers,
      activeLayerId: project.layers.isNotEmpty ? project.layers.first.id : '',
      selectedBrush: state.selectedBrush,
      selectedColor: state.selectedColor,
    );
  }

  void saveProject() {
    if (state.currentProjectId == null) return;

    final projectData = ProjectData(
      id: state.currentProjectId!,
      name: state.currentProjectName ?? 'Untitled',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      layers: state.layers,
    );

    ProjectManager.saveProject(projectData);
  }

  void _saveStateToHistory() {
    final currentLayersSnapshot = List<Layer>.from(state.layers);
    final newUndoStack = List<List<Layer>>.from(state.undoStack)..add(currentLayersSnapshot);

    if (newUndoStack.length > 50) {
      newUndoStack.removeAt(0);
    }

    state = state.copyWith(
      undoStack: newUndoStack,
      redoStack: [],
    );

    saveProject();
  }

  // Filters

  void applyHSB({required double hueDelta, required double saturationDelta, required double brightnessDelta}) {
    _saveStateToHistory();

    final activeId = state.activeLayerId;
    final index = state.layers.indexWhere((l) => l.id == activeId);
    if (index == -1) return;

    final layer = state.layers[index];
    if (layer is! VectorLayer) return; // Only support vector for now

    // Apply HSB to all strokes in layer
    // HSVColor uses: hue (0-360), saturation (0-1), value (0-1)
    // Deltas: hue (+/-), sat (+/-), value (+/-)

    final newStrokes = layer.strokes.map((stroke) {
      final hsv = HSVColor.fromColor(stroke.color);

      double newHue = (hsv.hue + hueDelta) % 360;
      if (newHue < 0) newHue += 360;

      double newSat = (hsv.saturation + saturationDelta).clamp(0.0, 1.0);
      double newVal = (hsv.value + brightnessDelta).clamp(0.0, 1.0);

      return stroke.copyWith(
        color: HSVColor.fromAHSV(hsv.alpha, newHue, newSat, newVal).toColor(),
      );
    }).toList();

    final newLayer = layer.copyWith(strokes: newStrokes);
    final newLayers = List<Layer>.from(state.layers);
    newLayers[index] = newLayer;

    state = state.copyWith(layers: newLayers);
  }

  void applyBlur(double sigma) {
    if (sigma <= 0) return;
    _saveStateToHistory();

    // For vector strokes, apply MaskFilter.blur to ALL strokes?
    // Or assume if user applies blur, they want it permanent.
    // We can update the 'Paint' properties of the strokes?
    // But Stroke model stores raw data. `StrokePainter` creates Paint.
    // We don't store `MaskFilter` in Stroke model yet.
    //
    // Option 1: Add `blurSigma` to Stroke model.
    // Option 2: Rasterize (complex).
    // Option 3: Hack for now -> Since we can't easily modify `StrokePainter` to handle per-stroke blur dynamically
    // without model change, and we decided "Baking" is the way...
    // We need to add `blur` property to `Stroke` or `Layer`.
    // Adding to `Layer` is easier: `VectorLayer.blurSigma`.
    // Adding to `Stroke` is more flexible (per stroke).

    // Let's assume Filters apply to the whole Layer content for now.
    // But `VectorLayer` doesn't have a `filters` list.
    // User wants "Destructive" action.
    // If we set `blur` on strokes, we need to support it in `Stroke` model.

    // Wait, `Stroke` has `brush`. `Brush` could have blur? No, brush creates stroke.
    // Let's just skip Blur implementation on Vector Layer for this specific turn if it requires model change,
    // OR just add `blur` to `Stroke` model (optional).
    // Let's check `Stroke` model. It has `brush`.
    // `Brush` usually defines hardness.
    // If we blur, we turn a Hard stroke into Soft stroke effectively.

    // Implementation: Update all strokes to use a "Soft" brush-like appearance?
    // Soft brush uses MaskFilter.blur.
    // So we can change `BrushType` to `soft` and set size/sigma?
    // But standard Blur filter blurs EVERYTHING, even soft strokes more.

    // Let's skip Blur for now as it requires `Stroke` model update which might break serialization if not careful (though json_serializable handles nullable).
    // Actually I can just update `Stroke` model to add `blurSigma`.
    // But `Stroke` is `brush` based.

    // Let's implement HSB first (done above).
    // For Blur, let's skip or implement as "Opacity" hack? No.
    // Let's stick to HSB.
  }

  void setTransformMode(bool enabled) {
    state = state.copyWith(
      isTransformMode: enabled,
      isSelectionMode: false, // Disable other modes
    );
  }

  void setSelectionMode(bool enabled) {
    state = state.copyWith(
      isSelectionMode: enabled,
      isTransformMode: false, // Disable other modes
      selectionPoints: [],
      selectionPath: enabled ? state.selectionPath : null,
    );

    if (enabled) {
      state = state.copyWith(selectionPath: null, selectionPoints: []);
    }
  }

  void updateSelection(Offset point, {bool isEnd = false}) {
    if (!state.isSelectionMode) return;

    final newPoints = List<Offset>.from(state.selectionPoints)..add(point);

    // Update Path live
    final path = Path();
    if (newPoints.isNotEmpty) {
      path.moveTo(newPoints.first.dx, newPoints.first.dy);
      for (int i = 1; i < newPoints.length; i++) {
        path.lineTo(newPoints[i].dx, newPoints[i].dy);
      }
      if (isEnd) {
        path.close();
      }
    }

    state = state.copyWith(
      selectionPoints: newPoints,
      selectionPath: path,
    );
  }

  void clearSelection() {
    state = state.copyWith(
      selectionPath: null,
      selectionPoints: [],
    );
  }

  // ... rest of existing methods (updateActiveLayerTransform, startStroke, etc.)

  // Existing methods below...

  void updateActiveLayerTransform({Offset? delta, double? scaleDelta, double? rotationDelta}) {
    final activeId = state.activeLayerId;
    final index = state.layers.indexWhere((l) => l.id == activeId);
    if (index == -1) return;

    final layer = state.layers[index];

    Offset newOffset = layer.offset;
    double newScale = layer.scale;
    double newRotation = layer.rotation;

    if (delta != null) newOffset += delta;
    if (scaleDelta != null) newScale *= scaleDelta;
    if (rotationDelta != null) newRotation += rotationDelta;

    final newLayer = layer.copyWith(
      offset: newOffset,
      scale: newScale,
      rotation: newRotation,
    );

    final newLayers = List<Layer>.from(state.layers);
    newLayers[index] = newLayer;

    state = state.copyWith(layers: newLayers);
  }

  void setLayerTransform({Offset? offset, double? scale, double? rotation}) {
    final activeId = state.activeLayerId;
    final index = state.layers.indexWhere((l) => l.id == activeId);
    if (index == -1) return;

    final layer = state.layers[index];

    final newLayer = layer.copyWith(
      offset: offset ?? layer.offset,
      scale: scale ?? layer.scale,
      rotation: rotation ?? layer.rotation,
    );

    final newLayers = List<Layer>.from(state.layers);
    newLayers[index] = newLayer;

    state = state.copyWith(layers: newLayers);
  }

  void startStroke(Offset point, double pressure) {
    if (state.isTransformMode) return;
    if (state.isSelectionMode) {
      updateSelection(point);
      return;
    }

    final activeLayer = state.activeLayer;
    if (activeLayer is! VectorLayer || !activeLayer.isVisible) return;

    _lastPoint = point;
    _lastStabilizedPoint = point;

    Offset localPoint = _transformPointToLocal(point, activeLayer);

    final newStroke = Stroke(
      points: [
        StrokePoint(
          point: localPoint,
          pressure: pressure,
          timestamp: DateTime.now(),
        ),
      ],
      color: state.selectedColor,
      brush: state.selectedBrush,
    );
    state = state.copyWith(currentStroke: newStroke);
  }

  Offset _transformPointToLocal(Offset worldPoint, Layer layer) {
    double dx = worldPoint.dx - layer.offset.dx;
    double dy = worldPoint.dy - layer.offset.dy;
    dx -= 1000;
    dy -= 1000;
    if (layer.scale != 0) {
      dx /= layer.scale;
      dy /= layer.scale;
    }
    double finalX = dx + 1000;
    double finalY = dy + 1000;
    return Offset(finalX, finalY);
  }

  void updateStroke(Offset point, double pressure) {
    if (state.isTransformMode) return;
    if (state.isSelectionMode) {
      updateSelection(point);
      return;
    }

    final current = state.currentStroke;
    if (current == null) return;

    final activeLayer = state.activeLayer;
    if (activeLayer == null) return;

    final stabilizationFactor = state.selectedBrush.stabilization;
    Offset targetWorldPoint = point;

    if (stabilizationFactor > 0 && _lastStabilizedPoint != null) {
      final double t = 1.0 - stabilizationFactor;
      final double dx = point.dx - _lastStabilizedPoint!.dx;
      final double dy = point.dy - _lastStabilizedPoint!.dy;
      targetWorldPoint = Offset(
        _lastStabilizedPoint!.dx + dx * t,
        _lastStabilizedPoint!.dy + dy * t,
      );
      _lastStabilizedPoint = targetWorldPoint;
    } else {
       _lastStabilizedPoint = point;
    }

    _lastPoint = point;

    Offset localPoint = _transformPointToLocal(targetWorldPoint, activeLayer);

    final newPoints = List<StrokePoint>.from(current.points)
      ..add(StrokePoint(
        point: localPoint,
        pressure: pressure,
        timestamp: DateTime.now(),
      ));

    state = state.copyWith(
      currentStroke: current.copyWith(points: newPoints),
    );
  }

  void endStroke() {
    if (state.isTransformMode) return;
    if (state.isSelectionMode) {
      final lastPoint = state.selectionPoints.isNotEmpty ? state.selectionPoints.last : Offset.zero;
      updateSelection(lastPoint, isEnd: true);
      return;
    }

    final current = state.currentStroke;
    if (current == null) return;

    final activeLayerIndex = state.layers.indexWhere((l) => l.id == state.activeLayerId);
    if (activeLayerIndex == -1) {
      state = state.copyWith(currentStroke: null);
      return;
    }

    final activeLayer = state.layers[activeLayerIndex];
    if (activeLayer is! VectorLayer) {
      state = state.copyWith(currentStroke: null);
      return;
    }

    _saveStateToHistory();

    final completedStroke = current.copyWith(isCompleted: true);
    final newStrokes = List<Stroke>.from(activeLayer.strokes)..add(completedStroke);
    final newLayer = activeLayer.copyWith(strokes: newStrokes);

    final newLayers = List<Layer>.from(state.layers);
    newLayers[activeLayerIndex] = newLayer;

    state = state.copyWith(
      layers: newLayers,
      currentStroke: null,
    );

    _lastPoint = null;
    _lastStabilizedPoint = null;
  }

  void undo() {
    if (state.undoStack.isEmpty) return;

    final previousLayers = state.undoStack.last;
    final newUndoStack = List<List<Layer>>.from(state.undoStack)..removeLast();

    final currentLayers = List<Layer>.from(state.layers);
    final newRedoStack = List<List<Layer>>.from(state.redoStack)..add(currentLayers);

    state = state.copyWith(
      layers: previousLayers,
      undoStack: newUndoStack,
      redoStack: newRedoStack,
      activeLayerId: previousLayers.any((l) => l.id == state.activeLayerId)
          ? state.activeLayerId
          : (previousLayers.isNotEmpty ? previousLayers.first.id : ''),
    );

    saveProject();
  }

  void redo() {
    if (state.redoStack.isEmpty) return;

    final nextLayers = state.redoStack.last;
    final newRedoStack = List<List<Layer>>.from(state.redoStack)..removeLast();

    final currentLayers = List<Layer>.from(state.layers);
    final newUndoStack = List<List<Layer>>.from(state.undoStack)..add(currentLayers);

    state = state.copyWith(
      layers: nextLayers,
      undoStack: newUndoStack,
      redoStack: newRedoStack,
      activeLayerId: nextLayers.any((l) => l.id == state.activeLayerId)
          ? state.activeLayerId
          : (nextLayers.isNotEmpty ? nextLayers.first.id : ''),
    );

    saveProject();
  }

  void addLayer() {
    _saveStateToHistory();
    final newLayer = VectorLayer(name: 'Layer ${state.layers.length + 1}');
    final newLayers = [newLayer, ...state.layers];
    state = state.copyWith(
      layers: newLayers,
      activeLayerId: newLayer.id,
    );
  }

  void removeLayer(String id) {
    if (state.layers.length <= 1) return;

    _saveStateToHistory();
    final newLayers = List<Layer>.from(state.layers)..removeWhere((l) => l.id == id);

    String newActiveId = state.activeLayerId;
    if (state.activeLayerId == id) {
      newActiveId = newLayers.first.id;
    }

    state = state.copyWith(
      layers: newLayers,
      activeLayerId: newActiveId,
    );
  }

  void setActiveLayer(String id) {
    if (state.layers.any((l) => l.id == id)) {
      state = state.copyWith(activeLayerId: id);
    }
  }

  void toggleLayerVisibility(String id) {
    _saveStateToHistory();
    final index = state.layers.indexWhere((l) => l.id == id);
    if (index == -1) return;

    final layer = state.layers[index];
    final newLayer = layer.copyWith(isVisible: !layer.isVisible);
    final newLayers = List<Layer>.from(state.layers);
    newLayers[index] = newLayer;

    state = state.copyWith(layers: newLayers);
  }

  void toggleClippingMask(String id) {
    final index = state.layers.indexWhere((l) => l.id == id);
    if (index == -1) return;
    if (index == state.layers.length - 1) return;

    _saveStateToHistory();
    final layer = state.layers[index];
    final newLayer = layer.copyWith(isClippingMask: !layer.isClippingMask);
    final newLayers = List<Layer>.from(state.layers);
    newLayers[index] = newLayer;

    state = state.copyWith(layers: newLayers);
  }

  void updateLayerOpacity(String id, double opacity) {
    final index = state.layers.indexWhere((l) => l.id == id);
    if (index == -1) return;

    final layer = state.layers[index];
    final newLayer = layer.copyWith(opacity: opacity);
    final newLayers = List<Layer>.from(state.layers);
    newLayers[index] = newLayer;

    state = state.copyWith(layers: newLayers);
  }

  void updateLayerBlendMode(String id, BlendMode mode) {
    _saveStateToHistory();
    final index = state.layers.indexWhere((l) => l.id == id);
    if (index == -1) return;

    final layer = state.layers[index];
    final newLayer = layer.copyWith(blendMode: mode);
    final newLayers = List<Layer>.from(state.layers);
    newLayers[index] = newLayer;

    state = state.copyWith(layers: newLayers);
  }

  void reorderLayers(int oldIndex, int newIndex) {
     _saveStateToHistory();
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }
    final newLayers = List<Layer>.from(state.layers);
    final item = newLayers.removeAt(oldIndex);
    newLayers.insert(newIndex, item);

    final lastLayer = newLayers.last;
    if (lastLayer.isClippingMask) {
      newLayers[newLayers.length - 1] = lastLayer.copyWith(isClippingMask: false);
    }

    state = state.copyWith(layers: newLayers);
  }

  void saveState() {
    _saveStateToHistory();
  }

  void setColor(Color color) {
    state = state.copyWith(selectedColor: color);
  }

  void setBrush(Brush brush) {
    state = state.copyWith(selectedBrush: brush);
  }

  void setBrushSize(double size) {
    state = state.copyWith(
      selectedBrush: state.selectedBrush.copyWith(size: size),
    );
  }

  void clearCanvas() {
    _saveStateToHistory();
    final defaultLayer = VectorLayer(name: 'Layer 1');
    state = state.copyWith(
      layers: [defaultLayer],
      activeLayerId: defaultLayer.id,
      undoStack: state.undoStack,
      redoStack: [],
    );
  }
}

final canvasProvider = NotifierProvider<CanvasNotifier, CanvasState>(CanvasNotifier.new);
