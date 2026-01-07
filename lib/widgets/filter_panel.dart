import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/canvas_state.dart';

class FilterPanel extends ConsumerStatefulWidget {
  const FilterPanel({super.key});

  @override
  ConsumerState<FilterPanel> createState() => _FilterPanelState();
}

class _FilterPanelState extends ConsumerState<FilterPanel> {
  String? _activeFilter; // 'hsb', 'blur'
  
  // HSB State
  double _hue = 0.0; // -180 to 180
  double _saturation = 0.0; // -1.0 to 1.0 (additive) or multiplier? 
                            // Usually multiplier: 1.0 = normal. 0.0 = grayscale. 2.0 = double.
                            // Or additive: +0.5 means add saturation.
                            // Let's stick to HSV model manipulation.
  double _brightness = 0.0; // -1.0 to 1.0 (additive)

  // Blur State
  double _blurSigma = 0.0;

  void _applyFilters() {
    if (_activeFilter == 'hsb') {
      ref.read(canvasProvider.notifier).applyHSB(
        hueDelta: _hue, 
        saturationDelta: _saturation, 
        brightnessDelta: _brightness
      );
    } else if (_activeFilter == 'blur') {
      ref.read(canvasProvider.notifier).applyBlur(_blurSigma);
    }
    
    // Reset local state? Or keep for further adjustments?
    // Usually filters are applied and committed.
    // Or we show preview. Vector filters are instant so preview is easy if we apply to state.
    // But `CanvasNotifier` will push undo stack. 
    // If we drag slider, we push 100 undo states.
    // We need preview mode or "Commit" button.
    // Let's use "Apply" button paradigm.
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Filters', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          if (_activeFilter == null) ...[
            Wrap(
              spacing: 8,
              children: [
                ActionChip(
                  label: const Text('HSB Adjust'),
                  onPressed: () {
                    setState(() {
                      _activeFilter = 'hsb';
                      _hue = 0.0;
                      _saturation = 0.0;
                      _brightness = 0.0;
                    });
                  },
                ),
                ActionChip(
                  label: const Text('Gaussian Blur'),
                  onPressed: () {
                    setState(() {
                      _activeFilter = 'blur';
                      _blurSigma = 0.0;
                    });
                  },
                ),
              ],
            ),
          ],
          if (_activeFilter == 'hsb') ...[
            Text('Hue: ${_hue.toStringAsFixed(1)}'),
            Slider(
              value: _hue,
              min: -180,
              max: 180,
              onChanged: (v) => setState(() => _hue = v),
            ),
            Text('Saturation: ${_saturation.toStringAsFixed(2)}'),
            Slider(
              value: _saturation,
              min: -1.0,
              max: 1.0,
              onChanged: (v) => setState(() => _saturation = v),
            ),
            Text('Brightness: ${_brightness.toStringAsFixed(2)}'),
            Slider(
              value: _brightness,
              min: -1.0,
              max: 1.0,
              onChanged: (v) => setState(() => _brightness = v),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => setState(() => _activeFilter = null),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    _applyFilters();
                    setState(() => _activeFilter = null);
                  },
                  child: const Text('Apply'),
                ),
              ],
            ),
          ],
          if (_activeFilter == 'blur') ...[
            Text('Blur Radius: ${_blurSigma.toStringAsFixed(1)}'),
            Slider(
              value: _blurSigma,
              min: 0.0,
              max: 20.0,
              onChanged: (v) => setState(() => _blurSigma = v),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => setState(() => _activeFilter = null),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    _applyFilters();
                    setState(() => _activeFilter = null);
                  },
                  child: const Text('Apply'),
                ),
              ],
            ),
          ]
        ],
      ),
    );
  }
}

