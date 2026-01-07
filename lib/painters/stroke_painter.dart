import 'dart:math' as math;
import 'dart:ui'; // Explicit import for ParagraphBuilder etc if needed, or just for Path
import 'package:flutter/material.dart';
import '../models/stroke.dart';
import '../models/layer.dart';
import '../models/brush.dart';

class StrokePainter extends CustomPainter {
  final List<Layer> layers;
  final String activeLayerId;
  final Stroke? currentStroke;

  // Selection Properties
  final bool isSelectionMode;
  final Path? selectionPath;
  final List<Offset> selectionPoints;

  StrokePainter({
    required this.layers,
    required this.activeLayerId,
    this.currentStroke,
    this.isSelectionMode = false,
    this.selectionPath,
    this.selectionPoints = const [],
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Apply Selection Clipping globally if a selection exists AND we are not just defining it.
    bool hasSelection = selectionPath != null;
    bool isDefiningSelection = isSelectionMode;

    // Clip Canvas if there is a selection and we are drawing/transforming (not defining)
    if (hasSelection && !isDefiningSelection) {
      canvas.save();
      canvas.clipPath(selectionPath!);
    }

    // Render Layers
    for (int i = layers.length - 1; i >= 0; i--) {
      final layer = layers[i];
      if (!layer.isVisible) continue;

      if (layer.isClippingMask) continue;

      List<Layer> clippingLayers = [];
      int checkIndex = i - 1;
      while (checkIndex >= 0 && layers[checkIndex].isClippingMask && layers[checkIndex].isVisible) {
        clippingLayers.add(layers[checkIndex]);
        checkIndex--;
      }

      if (clippingLayers.isNotEmpty) {
        _drawClippingGroup(canvas, size, layer, clippingLayers);
      } else {
        _drawLayer(canvas, size, layer);
      }
    }

    // Restore clipping if applied
    if (hasSelection && !isDefiningSelection) {
      canvas.restore();
    }

    // Render Selection Overlay (Marching Ants)
    if (isDefiningSelection) {
      if (selectionPoints.isNotEmpty) {
        final paint = Paint()
          ..color = Colors.blue
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0;

        final path = Path();
        path.moveTo(selectionPoints.first.dx, selectionPoints.first.dy);
        for (int i = 1; i < selectionPoints.length; i++) {
          path.lineTo(selectionPoints[i].dx, selectionPoints[i].dy);
        }

        // Draw points
        canvas.drawPath(path, paint);

        // Draw fill for preview?
        canvas.drawPath(path, Paint()..color = Colors.blue.withOpacity(0.1)..style = PaintingStyle.fill);

        // Draw start/end points
        canvas.drawCircle(selectionPoints.first, 4, Paint()..color = Colors.green);
        canvas.drawCircle(selectionPoints.last, 4, Paint()..color = Colors.red);
      }
    } else if (hasSelection) {
      // Draw marching ants (simple dashed line implementation)
      final paint = Paint()
        ..color = Colors.black
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;

      final paintWhite = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;

      // Draw simple outline if PathEffect is not easily available or problematic
      // Since dart:ui's PathEffect usage is complex without wrapper or recent API changes,
      // We will just draw a solid white line and a dashed black line on top using a manual loop or path metrics?
      // Actually, simple solid lines (white + black with alpha?) or just solid white + dashed black is best.

      // Drawing just solid lines for MVP stability
      canvas.drawPath(selectionPath!, paintWhite);

      // Manual dashed effect using computeMetrics
      // This is expensive but safe.
      try {
        final metrics = selectionPath!.computeMetrics();
        for (final metric in metrics) {
          double distance = 0.0;
          bool draw = true;
          while (distance < metric.length) {
            final double length = 10.0; // Dash length
            if (draw) {
              final extract = metric.extractPath(distance, distance + length);
              canvas.drawPath(extract, paint);
            }
            distance += length;
            draw = !draw;
          }
        }
      } catch (e) {
        // Fallback to solid if metrics fail
        canvas.drawPath(selectionPath!, paint);
      }
    }
  }

  void _drawClippingGroup(Canvas canvas, Size size, Layer baseLayer, List<Layer> clippingLayers) {
    canvas.saveLayer(null, Paint());
    _drawLayer(canvas, size, baseLayer);

    for (final clipLayer in clippingLayers) {
      canvas.saveLayer(
        null,
        Paint()
          ..color = Colors.black.withOpacity(clipLayer.opacity)
          ..blendMode = BlendMode.srcATop
      );
      _drawLayer(canvas, size, clipLayer);
      canvas.restore();
    }
    canvas.restore();
  }

  void _drawLayer(Canvas canvas, Size size, Layer layer) {
    canvas.save();

    // Apply Layer Transforms
    canvas.translate(layer.offset.dx, layer.offset.dy);

    canvas.translate(1000, 1000); // Move to center
    canvas.rotate(layer.rotation);
    canvas.scale(layer.scale);
    canvas.translate(-1000, -1000); // Move back

    canvas.saveLayer(
      null,
      Paint()
        ..color = Colors.black.withOpacity(layer.opacity)
        ..blendMode = layer.blendMode,
    );

    _drawLayerContent(canvas, layer);

    canvas.restore();
    canvas.restore();
  }

  void _drawLayerContent(Canvas canvas, Layer layer) {
    if (layer is VectorLayer) {
      for (final stroke in layer.strokes) {
        _drawStroke(canvas, stroke);
      }

      // Current stroke logic
      if (layer.id == activeLayerId && currentStroke != null) {
        _drawStroke(canvas, currentStroke!);
      }
    }
  }

  void _drawStroke(Canvas canvas, Stroke stroke) {
    if (stroke.points.isEmpty) return;

    // Handle different brush types
    switch (stroke.brush.type) {
      case BrushType.soft:
        _drawSoftStroke(canvas, stroke);
        break;
      case BrushType.textured:
        _drawTexturedStroke(canvas, stroke);
        break;
      case BrushType.hard:
      default:
        _drawHardStroke(canvas, stroke);
        break;
    }
  }

  void _drawHardStroke(Canvas canvas, Stroke stroke) {
    final paint = Paint()
      ..color = stroke.color
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke.strokeWidth;

    final path = Path();
    path.moveTo(stroke.points.first.point.dx, stroke.points.first.point.dy);

    for (int i = 1; i < stroke.points.length; i++) {
      final p = stroke.points[i].point;
      path.lineTo(p.dx, p.dy);
    }

    canvas.drawPath(path, paint);
  }

  void _drawSoftStroke(Canvas canvas, Stroke stroke) {
    final sigma = stroke.strokeWidth * 0.3;

    final paint = Paint()
      ..color = stroke.color
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke.strokeWidth
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, sigma);

    final path = Path();
    path.moveTo(stroke.points.first.point.dx, stroke.points.first.point.dy);

    for (int i = 1; i < stroke.points.length; i++) {
      final p = stroke.points[i].point;
      path.lineTo(p.dx, p.dy);
    }

    canvas.drawPath(path, paint);
  }

  void _drawTexturedStroke(Canvas canvas, Stroke stroke) {
    final double spacing = stroke.brush.size * (stroke.brush.spacing > 0 ? stroke.brush.spacing : 0.1);

    final paint = Paint()
      ..color = stroke.color
      ..style = PaintingStyle.fill;

    if (stroke.points.length < 2) {
      canvas.drawCircle(stroke.points.first.point, stroke.brush.size / 2, paint);
      return;
    }

    double distanceCovered = 0.0;
    canvas.drawCircle(stroke.points.first.point, stroke.brush.size / 2, paint);

    for (int i = 0; i < stroke.points.length - 1; i++) {
      final p1 = stroke.points[i].point;
      final p2 = stroke.points[i+1].point;

      final double distance = (p2 - p1).distance;
      if (distance == 0) continue;

      final Vector2 direction = Vector2(p2.dx - p1.dx, p2.dy - p1.dy)..normalize();

      double currentDist = spacing - (distanceCovered % spacing);
      if (currentDist > distance) {
        distanceCovered += distance;
        continue;
      }

      while (currentDist <= distance) {
        final Offset pos = p1 + Offset(direction.x * currentDist, direction.y * currentDist);
        canvas.drawCircle(pos, stroke.brush.size / 2, paint);
        currentDist += spacing;
      }

      distanceCovered += distance;
    }
  }

  @override
  bool shouldRepaint(covariant StrokePainter oldDelegate) {
    return oldDelegate.layers != layers ||
        oldDelegate.activeLayerId != activeLayerId ||
        oldDelegate.currentStroke != currentStroke ||
        oldDelegate.isSelectionMode != isSelectionMode ||
        oldDelegate.selectionPath != selectionPath ||
        oldDelegate.selectionPoints != selectionPoints;
  }
}

// Helper for Vector math
class Vector2 {
  double x, y;
  Vector2(this.x, this.y);
  void normalize() {
    double l = math.sqrt(x*x + y*y);
    if (l != 0) {
      x /= l;
      y /= l;
    }
  }
}
