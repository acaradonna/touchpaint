# Technical Feasibility & Architecture Decisions

## 1. Rendering Engine
**Decision**: **Flutter CustomPainter (Canvas API)** with **Impeller**.

- **Rationale**:
    - **CustomPainter**: Provides direct access to the Skia/Impeller canvas. Sufficient for vector paths and basic bitmap compositing.
    - **Impeller**: Now the default on iOS and Android (preview). Solves shader compilation jank.
    - **Future Upgrade**: `flutter_gpu` (wgpu) for compute shaders if fluid simulation (watercolor) is needed later.

## 2. Input Handling
**Decision**: `Listener` + `GestureDetector` + `PointerEvent`.

- **Stylus Data**:
    - `pressure`: Available on `PointerMoveEvent`.
    - `tilt`: `tilt` and `orientation` properties.
    - **Coalescing**: Flutter coalesces high-frequency events. We must process `event.coalescedEvents` to get smooth curves on 120Hz displays.
    - **Prediction**: Use `event.predictedEvents` to reduce perceived latency (draw "ahead" of the actual rendered frame).

## 3. Data Model (Hybrid)
**Decision**: **Vector-first stroke storage, Raster-cached rendering.**

- **Storage**: List of `Stroke` objects.
    - `Stroke`: List of `Point` (x, y, pressure, tilt).
    - `Brush`: Parameters for the stroke.
- **Rendering Strategy**:
    - **Active Stroke**: Rendered as a vector path on top of the canvas.
    - **Completed Strokes**: Drawn into a `Picture` or `Image` (Raster) layer to avoid re-rendering thousands of paths every frame (RepaintBoundary).

## 4. State Management
**Decision**: **Riverpod**.

- **Rationale**:
    - Excellent for dependency injection (CanvasController, BrushService).
    - Granular rebuilds (only repaint the layer list when changed, not the canvas).

