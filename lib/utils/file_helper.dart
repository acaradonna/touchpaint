import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';
import 'package:file_picker/file_picker.dart';

class FileHelper {
  /// Saves the recorded picture (or image) to the gallery.
  /// 
  /// [image] is the ui.Image rendered from the canvas.
  /// [name] is the optional filename.
  static Future<bool> saveImageToGallery(ui.Image image, {String name = 'touchpaint'}) async {
    try {
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return false;
      
      final bytes = byteData.buffer.asUint8List();
      
      final result = await ImageGallerySaver.saveImage(
        bytes,
        quality: 100,
        name: "${name}_${DateTime.now().millisecondsSinceEpoch}",
      );
      
      return result['isSuccess'] ?? false;
    } catch (e) {
      debugPrint('Error saving to gallery: $e');
      return false;
    }
  }

  /// Saves the image to a specific file path chosen by the user (Desktop/Mobile generic).
  /// For Web, this might need `dart:html` anchor download.
  static Future<bool> exportImageToFile(ui.Image image) async {
    try {
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return false;
      final bytes = byteData.buffer.asUint8List();

      String? outputFile;
      if (Platform.isAndroid || Platform.isIOS) {
        // On Mobile, prefer Gallery, or standard file picker if explicit "Export"
        // For simplicity, let's treat "Export" as "Save to Device/Files"
        // file_picker might not support saving on all platforms easily (saveFile is desktop mostly?)
        // Let's use getApplicationDocumentsDirectory and share? 
        // Or just return bytes?
        
        // For now, implement Desktop "Save As" via FilePicker.
        return false; // Handled by saveImageToGallery for mobile
      } else {
        outputFile = await FilePicker.platform.saveFile(
          dialogTitle: 'Export Image',
          fileName: 'drawing.png',
          type: FileType.image,
        );
      }

      if (outputFile == null) {
        // User canceled
        return false;
      }

      final file = File(outputFile);
      await file.writeAsBytes(bytes);
      return true;
    } catch (e) {
      debugPrint('Error exporting file: $e');
      return false;
    }
  }
}

