import 'dart:io';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

class ImageHelper {
  static Future<String?> saveImagePermanently(String sourcePath) async {
    try {
      print('📸 Guardando imagen permanentemente...');
      
      // Obtener directorio de documentos de la app
      final appDir = await getApplicationDocumentsDirectory();
      final imagesDir = Directory('${appDir.path}/product_images');
      
      // Crear directorio si no existe
      if (!await imagesDir.exists()) {
        await imagesDir.create(recursive: true);
        print('📁 Directorio de imágenes creado: ${imagesDir.path}');
      }
      
      // Generar nombre único para la imagen
      final fileName = '${DateTime.now().millisecondsSinceEpoch}${path.extension(sourcePath)}';
      final targetPath = '${imagesDir.path}/$fileName';
      
      // Copiar imagen al directorio interno
      final sourceFile = File(sourcePath);
      await sourceFile.copy(targetPath);
      
      print('✅ Imagen guardada en: $targetPath');
      return targetPath;
    } catch (e) {
      print('❌ Error al guardar imagen: $e');
      return null;
    }
  }

  static Future<void> deleteImage(String? imagePath) async {
    if (imagePath == null) return;
    
    try {
      final file = File(imagePath);
      if (await file.exists()) {
        await file.delete();
        print('🗑️ Imagen eliminada: $imagePath');
      }
    } catch (e) {
      print('⚠️ Error al eliminar imagen: $e');
    }
  }

  static Future<void> deleteAllImages() async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final imagesDir = Directory('${appDir.path}/product_images');
      
      if (await imagesDir.exists()) {
        await imagesDir.delete(recursive: true);
        print('🗑️ Todas las imágenes eliminadas');
      }
    } catch (e) {
      print('⚠️ Error al eliminar imágenes: $e');
    }
  }
}

