import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/canvas_state.dart';
import '../painters/stroke_painter.dart';

// Define a global provider for the RepaintBoundary key.
// This allows the Toolbar (which is a sibling) to access the RenderObject.
final canvasKeyProvider = Provider<GlobalKey>((ref) => GlobalKey());

class TouchCanvas extends ConsumerStatefulWidget {
  const TouchCanvas({super.key});

  @override
  ConsumerState<TouchCanvas> createState() => _TouchCanvasState();
}

class _TouchCanvasState extends ConsumerState<TouchCanvas> {
  final TransformationController _transformationController = TransformationController();

  // Transient state for gesture handling
  Offset? _initialLayerOffset;
  double? _initialLayerScale;
  double? _initialLayerRotation;
  Offset? _initialFocalPoint;

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canvasState = ref.watch(canvasProvider);
    final canvasNotifier = ref.read(canvasProvider.notifier);
    final canvasKey = ref.watch(canvasKeyProvider);

    final isTransformMode = canvasState.isTransformMode;
    final isSelectionMode = canvasState.isSelectionMode;

    return InteractiveViewer(
      transformationController: _transformationController,
      panEnabled: !isTransformMode && !isSelectionMode && false, // Always false for 1-finger to allow drawing
      scaleEnabled: !isTransformMode && !isSelectionMode, // Disable Viewport zoom in modes
      boundaryMargin: const EdgeInsets.all(1000),
      minScale: 0.1,
      maxScale: 10.0,
      constrained: false,
      child: SizedBox(
        width: 2000,
        height: 2000,
        child: Container(
          color: Colors.white,
          child: Stack(
            children: [
              // Main Drawing / Rendering Layer
              Listener(
                onPointerDown: (isTransformMode) ? null : (event) {
                  // If Selection Mode, we also start "stroke" which is handled as selection update in Notifier
                  canvasNotifier.startStroke(event.localPosition, event.pressure);
                },
                onPointerMove: (isTransformMode) ? null : (event) {
                  canvasNotifier.updateStroke(event.localPosition, event.pressure);
                },
                onPointerUp: (isTransformMode) ? null : (event) {
                  canvasNotifier.endStroke();
                },
                child: RepaintBoundary(
                  key: canvasKey, // Attach global key here for export
                  child: CustomPaint(
                    painter: StrokePainter(
                      layers: canvasState.layers,
                      activeLayerId: canvasState.activeLayerId,
                      currentStroke: canvasState.currentStroke,
                      isSelectionMode: canvasState.isSelectionMode,
                      selectionPath: canvasState.selectionPath,
                      selectionPoints: canvasState.selectionPoints,
                    ),
                    size: Size.infinite,
                  ),
                ),
              ),

              // Transform Gesture Handler (Only visible/active in Transform Mode)
              if (isTransformMode)
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent, // Capture events
                    onScaleStart: (details) {
                      canvasNotifier.saveState(); // Save before transform starts

                      final activeLayer = canvasState.activeLayer;
                      if (activeLayer != null) {
                        _initialLayerOffset = activeLayer.offset;
                        _initialLayerScale = activeLayer.scale;
                        _initialLayerRotation = activeLayer.rotation;
                        _initialFocalPoint = details.localFocalPoint;
                      }
                    },
                    onScaleUpdate: (details) {
                      if (_initialLayerOffset == null || _initialLayerScale == null || _initialLayerRotation == null) {
                        return;
                      }

                      final offsetDelta = details.localFocalPoint - _initialFocalPoint!;

                      canvasNotifier.setLayerTransform(
                        offset: _initialLayerOffset! + offsetDelta,
                        scale: _initialLayerScale! * details.scale,
                        rotation: _initialLayerRotation! + details.rotation,
                      );
                    },
                    onScaleEnd: (details) {
                      _initialLayerOffset = null;
                      _initialLayerScale = null;
                      _initialLayerRotation = null;
                      _initialFocalPoint = null;
                    },
                    child: Container(
                      color: Colors.transparent, // Needed to catch hits
                    ),
                  ),
                ),

              // Global Listener for Multi-finger taps (Undo/Redo)
              // We put this at the bottom of stack (visually top) but allow hit test through?
              // Actually if we are drawing, the Listener above captures it.
              // We need this to receive events even if drawing.
              // Listener captures pointer events.
              // If we put it *above* the drawing listener, it will see events first.

              Positioned.fill(
                child: _MultiFingerGestureDetector(
                  onTwoFingerTap: () => canvasNotifier.undo(),
                  onThreeFingerTap: () => canvasNotifier.redo(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MultiFingerGestureDetector extends StatefulWidget {
  final VoidCallback onTwoFingerTap;
  final VoidCallback onThreeFingerTap;

  const _MultiFingerGestureDetector({
    required this.onTwoFingerTap,
    required this.onThreeFingerTap,
  });

  @override
  State<_MultiFingerGestureDetector> createState() => _MultiFingerGestureDetectorState();
}

class _MultiFingerGestureDetectorState extends State<_MultiFingerGestureDetector> {
  int _pointerCount = 0;
  DateTime? _lastTapTime;

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (event) {
        _pointerCount++;
        _lastTapTime = DateTime.now();
      },
      onPointerUp: (event) {
        if (_lastTapTime != null) {
          final duration = DateTime.now().difference(_lastTapTime!);
          if (duration.inMilliseconds < 250) {
            if (_pointerCount == 2) {
              widget.onTwoFingerTap();
            } else if (_pointerCount == 3) {
              widget.onThreeFingerTap();
            }
          }
        }
        _pointerCount--;
        if (_pointerCount < 0) _pointerCount = 0;
      },
      onPointerCancel: (event) {
        _pointerCount--;
        if (_pointerCount < 0) _pointerCount = 0;
      },
      child: Container(color: Colors.transparent),
    );
  }
}
