import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/canvas_state.dart';
import '../models/layer.dart';

class LayerPanel extends ConsumerWidget {
  const LayerPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canvasState = ref.watch(canvasProvider);
    final canvasNotifier = ref.read(canvasProvider.notifier);
    final activeLayer = canvasState.activeLayer;

    return Container(
      color: Colors.grey[200],
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text('Layers', style: Theme.of(context).textTheme.titleLarge),
          ),

          // Active Layer Controls
          if (activeLayer != null) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Opacity: ${(activeLayer.opacity * 100).toInt()}%'),
                  Slider(
                    value: activeLayer.opacity,
                    onChanged: (value) {
                      canvasNotifier.updateLayerOpacity(activeLayer.id, value);
                    },
                    onChangeEnd: (value) {
                       canvasNotifier.saveState(); // Save history on drag end
                    },
                  ),
                  Row(
                    children: [
                      const Text('Blend Mode: '),
                      Expanded(
                        child: DropdownButton<BlendMode>(
                          isExpanded: true,
                          value: activeLayer.blendMode,
                          items: BlendMode.values.map((mode) {
                            return DropdownMenuItem(
                              value: mode,
                              child: Text(mode.toString().split('.').last),
                            );
                          }).toList(),
                          onChanged: (mode) {
                            if (mode != null) {
                              canvasNotifier.updateLayerBlendMode(activeLayer.id, mode);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      const Text('Clipping Mask: '),
                      Switch(
                        value: activeLayer.isClippingMask,
                        onChanged: (value) {
                          canvasNotifier.toggleClippingMask(activeLayer.id);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(),
          ],

          // Layer List
          Expanded(
            child: ReorderableListView.builder(
              onReorder: (oldIndex, newIndex) {
                canvasNotifier.reorderLayers(oldIndex, newIndex);
              },
              itemCount: canvasState.layers.length,
              itemBuilder: (context, index) {
                final layer = canvasState.layers[index];
                final isActive = layer.id == canvasState.activeLayerId;

                return Dismissible(
                  key: ValueKey(layer.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 16.0),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  confirmDismiss: (direction) async {
                     if (canvasState.layers.length <= 1) return false;
                     return true;
                  },
                  onDismissed: (direction) {
                    canvasNotifier.removeLayer(layer.id);
                  },
                  child: ListTile(
                    selected: isActive,
                    selectedTileColor: Colors.blue[100],
                    leading: IconButton(
                      icon: Icon(layer.isVisible ? Icons.visibility : Icons.visibility_off),
                      onPressed: () {
                        canvasNotifier.toggleLayerVisibility(layer.id);
                      },
                    ),
                    title: Row(
                      children: [
                        if (layer.isClippingMask)
                          const Padding(
                            padding: EdgeInsets.only(right: 8.0),
                            child: Icon(Icons.subdirectory_arrow_right, size: 16),
                          ),
                        Text(layer.name),
                      ],
                    ),
                    onTap: () {
                      canvasNotifier.setActiveLayer(layer.id);
                    },
                    trailing: const Icon(Icons.drag_handle),
                  ),
                );
              },
            ),
          ),

          // Add Layer Button
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: ElevatedButton.icon(
              onPressed: () {
                canvasNotifier.addLayer();
              },
              icon: const Icon(Icons.add),
              label: const Text('New Layer'),
            ),
          ),
        ],
      ),
    );
  }
}
