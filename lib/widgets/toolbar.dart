import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/canvas_state.dart';
import '../models/brush.dart';
import '../utils/file_helper.dart';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'gallery.dart';
import 'filter_panel.dart';
import 'touch_canvas.dart'; // Import for canvasKeyProvider

class Toolbar extends ConsumerStatefulWidget {
  const Toolbar({super.key});

  @override
  ConsumerState<Toolbar> createState() => _ToolbarState();
}

class _ToolbarState extends ConsumerState<Toolbar> {

  Future<void> _handleExport() async {
    final key = ref.read(canvasKeyProvider);
    final boundary = key.currentContext?.findRenderObject() as RenderRepaintBoundary?;

    if (boundary == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Canvas not found")));
      return;
    }

    try {
      final image = await boundary.toImage(pixelRatio: 3.0);

      if (!mounted) return;

      final result = await showDialog<String>(
        context: context,
        builder: (ctx) => SimpleDialog(
          title: const Text("Export Image"),
          children: [
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, 'gallery'),
              child: const Text("Save to Gallery"),
            ),
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, 'file'),
              child: const Text("Save to File..."),
            ),
          ],
        ),
      );

      if (result == null) return;

      bool success = false;
      if (result == 'gallery') {
        success = await FileHelper.saveImageToGallery(image);
      } else {
        success = await FileHelper.exportImageToFile(image);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(success ? "Saved successfully" : "Save failed")),
      );

    } catch (e) {
      debugPrint("Export error: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Export Error: $e")));
      }
    }
  }

  void _showFilters() {
    showDialog(
      context: context,
      builder: (context) => const Dialog(
        child: FilterPanel(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canvasState = ref.watch(canvasProvider);
    final canvasNotifier = ref.read(canvasProvider.notifier);

    final canUndo = canvasState.undoStack.isNotEmpty;
    final canRedo = canvasState.redoStack.isNotEmpty;
    final isTransformMode = canvasState.isTransformMode;
    final isSelectionMode = canvasState.isSelectionMode;

    return Card(
      elevation: 4,
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Gallery Button
            Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const GalleryScreen()),
                      );
                    },
                    icon: const Icon(Icons.grid_view),
                    label: const Text("Gallery"),
                  ),
                ),
              ],
            ),
            const Divider(),

            // Mode Toggle (Draw/Transform/Selection)
            Row(
               children: [
                 Expanded(
                   child: ToggleButtons(
                     isSelected: [
                       !isTransformMode && !isSelectionMode, // Draw (Brush)
                       isTransformMode,
                       isSelectionMode
                     ],
                     onPressed: (index) {
                       if (index == 0) {
                         canvasNotifier.setTransformMode(false);
                         canvasNotifier.setSelectionMode(false);
                       } else if (index == 1) {
                         canvasNotifier.setTransformMode(true);
                       } else if (index == 2) {
                         canvasNotifier.setSelectionMode(true);
                       }
                     },
                     children: const [
                       Tooltip(message: 'Brush', child: Padding(
                         padding: EdgeInsets.symmetric(horizontal: 12.0),
                         child: Icon(Icons.brush),
                       )),
                       Tooltip(message: 'Transform Layer', child: Padding(
                         padding: EdgeInsets.symmetric(horizontal: 12.0),
                         child: Icon(Icons.transform),
                       )),
                       Tooltip(message: 'Selection Tool', child: Padding(
                         padding: EdgeInsets.symmetric(horizontal: 12.0),
                         child: Icon(Icons.select_all),
                       )),
                     ],
                   ),
                 ),
               ],
            ),
            if (isSelectionMode)
              Row(
                children: [
                  TextButton(
                    onPressed: () => canvasNotifier.clearSelection(),
                    child: const Text("Clear Selection", style: TextStyle(fontSize: 10)),
                  ),
                ],
              ),
            const Divider(),

            // Filters
            Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: _showFilters,
                    icon: const Icon(Icons.tune),
                    label: const Text("Filters"),
                  ),
                ),
              ],
            ),
            const Divider(),

            // Undo/Redo/Clear
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  icon: const Icon(Icons.undo),
                  onPressed: canUndo ? () => canvasNotifier.undo() : null,
                ),
                IconButton(
                  icon: const Icon(Icons.redo),
                  onPressed: canRedo ? () => canvasNotifier.redo() : null,
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => canvasNotifier.clearCanvas(),
                ),
              ],
            ),
            const Divider(),

            // Export
            Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: _handleExport,
                    icon: const Icon(Icons.save_alt),
                    label: const Text("Export PNG"),
                  ),
                ),
              ],
            ),
            const Divider(),

            // Brush Selection (Hide in Transform Mode? Optional)
            if (!isTransformMode) ...[
              const Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: EdgeInsets.only(bottom: 4.0),
                  child: Text("Brushes", style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _BrushButton(Brush.defaultHard),
                    _BrushButton(Brush.defaultSoft),
                    _BrushButton(Brush.defaultStreamline),
                  ],
                ),
              ),
              const Divider(),

              // Stroke Width
              Row(
                children: [
                  const Icon(Icons.line_weight, size: 16),
                  Expanded(
                    child: Slider(
                      value: canvasState.selectedBrush.size,
                      min: 1.0,
                      max: 50.0,
                      onChanged: (value) => canvasNotifier.setBrushSize(value),
                    ),
                  ),
                  Text(canvasState.selectedBrush.size.toStringAsFixed(1)),
                ],
              ),
              const Divider(),

              // Colors
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _ColorButton(Colors.black),
                    _ColorButton(Colors.red),
                    _ColorButton(Colors.green),
                    _ColorButton(Colors.blue),
                    _ColorButton(Colors.yellow),
                    _ColorButton(Colors.purple),
                    _ColorButton(Colors.white),
                  ],
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }
}

class _BrushButton extends ConsumerWidget {
  final Brush brush;

  const _BrushButton(this.brush);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedBrushId = ref.watch(canvasProvider).selectedBrush.id;
    final isSelected = selectedBrushId == brush.id;

    return Tooltip(
      message: brush.name,
      child: GestureDetector(
        onTap: () {
          final currentSize = ref.read(canvasProvider).selectedBrush.size;
          ref.read(canvasProvider.notifier).setBrush(brush.copyWith(size: currentSize));
        },
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isSelected ? Colors.blue.withOpacity(0.2) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? Colors.blue : Colors.grey.withOpacity(0.2),
            ),
          ),
          child: Column(
            children: [
              Icon(
                Icons.brush,
                color: isSelected ? Colors.blue : Colors.grey,
                size: 20,
              ),
              Text(
                brush.name.split(' ').first,
                style: TextStyle(
                  fontSize: 10,
                  color: isSelected ? Colors.blue : Colors.black,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ColorButton extends ConsumerWidget {
  final Color color;

  const _ColorButton(this.color);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedColor = ref.watch(canvasProvider).selectedColor;
    final isSelected = selectedColor == color;

    return GestureDetector(
      onTap: () {
        ref.read(canvasProvider.notifier).setColor(color);
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected ? Colors.grey : Colors.grey.withOpacity(0.2),
            width: isSelected ? 3 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  )
                ]
              : null,
        ),
      ),
    );
  }
}
