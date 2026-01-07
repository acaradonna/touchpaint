import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'widgets/touch_canvas.dart';
import 'widgets/toolbar.dart';
import 'widgets/layer_panel.dart';

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TouchPaint',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const TouchPaintHome(),
    );
  }
}

class TouchPaintHome extends StatelessWidget {
  const TouchPaintHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Wrap with ProviderScope if needed for scoped providers, but app root has it.
          // Using TouchCanvas inside Stack.
          const TouchCanvas(),
          // Right-side Toolbar
          Positioned(
            top: 40,
            right: 16,
            width: 250,
            child: const Toolbar(),
          ),
          // Left-side Layer Panel
          Positioned(
            top: 40,
            left: 16,
            bottom: 40,
            width: 300,
            child: const Card(
              elevation: 4,
              clipBehavior: Clip.antiAlias,
              child: LayerPanel(),
            ),
          ),
        ],
      ),
    );
  }
}
