// lib/services/local_storage_service.dart
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static const String _propertyImagesKey = 'property_images';

  /// Save image data locally in JSON format under property ID
  Future<bool> savePropertyImage({
    required String propertyId,
    required String imagePath,
  }) async {
    try {
      print('Saving image for property: $propertyId');

      // Get shared preferences
      final prefs = await SharedPreferences.getInstance();

      // Get existing property images data
      final String? existingData = prefs.getString(_propertyImagesKey);
      Map<String, dynamic> propertyImages = {};

      if (existingData != null) {
        propertyImages = json.decode(existingData);
      }

      // Copy image to app's documents directory
      final Directory appDir = await getApplicationDocumentsDirectory();
      final String fileName = 'property_${propertyId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final String newPath = '${appDir.path}/$fileName';

      // Copy file
      final File sourceFile = File(imagePath);
      await sourceFile.copy(newPath);

      // Create image data
      final imageData = {
        'propertyId': propertyId,
        'imagePath': newPath,
        'originalPath': imagePath,
        'fileName': fileName,
        'uploadedAt': DateTime.now().toIso8601String(),
        'fileSize': await sourceFile.length(),
      };

      // Add to property images list
      if (propertyImages.containsKey(propertyId)) {
        // Property already has images, add to the list
        List<dynamic> images = propertyImages[propertyId];
        images.add(imageData);
        propertyImages[propertyId] = images;
      } else {
        // First image for this property
        propertyImages[propertyId] = [imageData];
      }

      // Save updated data
      final String jsonData = json.encode(propertyImages);
      await prefs.setString(_propertyImagesKey, jsonData);

      print('Image saved locally: $newPath');
      print('Total images for property $propertyId: ${(propertyImages[propertyId] as List).length}');

      return true;
    } catch (e) {
      print(' Error saving image locally: $e');
      return false;
    }
  }

  /// Get all images for a specific property
  Future<List<Map<String, dynamic>>> getPropertyImages(String propertyId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? existingData = prefs.getString(_propertyImagesKey);

      if (existingData == null) {
        return [];
      }

      Map<String, dynamic> propertyImages = json.decode(existingData);

      if (propertyImages.containsKey(propertyId)) {
        List<dynamic> images = propertyImages[propertyId];
        return images.map((e) => e as Map<String, dynamic>).toList();
      }

      return [];
    } catch (e) {
      print(' Error getting property images: $e');
      return [];
    }
  }

  /// Get all stored property images
  Future<Map<String, dynamic>> getAllPropertyImages() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? existingData = prefs.getString(_propertyImagesKey);

      if (existingData == null) {
        return {};
      }

      return json.decode(existingData);
    } catch (e) {
      print('Error getting all property images: $e');
      return {};
    }
  }

  /// Delete a specific image
  Future<bool> deletePropertyImage({
    required String propertyId,
    required String imagePath,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? existingData = prefs.getString(_propertyImagesKey);

      if (existingData == null) {
        return false;
      }

      Map<String, dynamic> propertyImages = json.decode(existingData);

      if (propertyImages.containsKey(propertyId)) {
        List<dynamic> images = propertyImages[propertyId];
        images.removeWhere((img) => img['imagePath'] == imagePath);

        // Delete the physical file
        final File file = File(imagePath);
        if (await file.exists()) {
          await file.delete();
        }

        if (images.isEmpty) {
          propertyImages.remove(propertyId);
        } else {
          propertyImages[propertyId] = images;
        }

        await prefs.setString(_propertyImagesKey, json.encode(propertyImages));
        print(' Image deleted: $imagePath');
        return true;
      }

      return false;
    } catch (e) {
      print(' Error deleting image: $e');
      return false;
    }
  }

  /// Clear all property images
  Future<bool> clearAllPropertyImages() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_propertyImagesKey);
      print(' All property images cleared');
      return true;
    } catch (e) {
      print(' Error clearing images: $e');
      return false;
    }
  }
}