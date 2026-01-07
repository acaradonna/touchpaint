# TouchPaint Technical Specification

## 1. Overview
TouchPaint is a high-performance, professional-grade painting application for touchscreens, built with Flutter. It aims to replicate the feel of natural media (Procreate/Fresco) while providing advanced digital features.

## 2. Architecture
- **Framework**: Flutter (Stable channel).
- **Target Platforms**: iOS (iPad), Android (Tablets), Windows/macOS (Surface/Wacom support).
- **State Management**: **Riverpod** (v2.x).
- **Rendering Engine**: **Impeller** (via `CustomPainter`).
    - *Note*: Will migrate specific brush calculations to Fragment Shaders (umbra/flutter_shaders) if CPU performance bottlenecks.

## 3. Core Components

### 3.1. The Canvas (`TouchCanvas`)
- **Widget Structure**:
    - `Stack`:
        - `InteractiveViewer` (or custom gesture handler) for infinite pan/zoom.
        - `RepaintBoundary` (Layer Compositor).
        - `CustomPaint` (Active Stroke Overlay).
- **Coordinate Systems**:
    - *Screen Space*: Raw pointer coordinates.
    - *Canvas Space*: Transformed coordinates (pan/zoom applied).

### 3.2. Brush Engine (`BrushService`)
- **Input**: `PointerEvent` stream.
- **Processing**:
    - Smoothing (Catmull-Rom splines).
    - Dynamics (Pressure -> Size/Opacity).
- **Output**: `Path` or `Vertices` for rendering.
- **Types**:
    - *Basic*: Vector path with variable width.
    - *Textured*: Bitmap splatting along path (requires shader or heavy image composition).

### 3.3. Layer System (`LayerController`)
- **Model**:
    - `Layer`: Abstract base class.
    - `BitmapLayer`: Raster pixel data (for complex blending/baking).
    - `VectorLayer`: Retains stroke data (re-editable).
- **Compositing**:
    - `BlendMode`: Supported natively by Flutter `Canvas.saveLayer`.

## 4. Data Model
- **Project File (`.tpp`)**:
    - Format: Zip archive containing:
        - `manifest.json`: Dimensions, layer order, metadata.
        - `layers/`: Folder containing raw binary stroke data or PNG bitmaps.
        - `thumbnail.png`: Preview image.

## 5. Input Handling
- **Stylus Priority**:
    - Differentiate `PointerDeviceKind.stylus` vs `touch`.
    - Palm Rejection: Ignore touch events if stylus is active (or map touch to gestures).
- **High Fidelity**:
    - Iterate through `event.coalescedEvents` to capture sub-frame movement.
    - Use `event.predictedEvents` for latency masking.

## 6. Performance Goals
- **Latency**: < 16ms (1 frame at 60hz).
- **Memory**:
    - Use `ui.Image` for baked layers to save memory vs retaining 10k+ vector paths.
    - Tiled rendering for canvases larger than texture limits (usually 4096px or 8192px).
