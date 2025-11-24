// lib/services/camera_service.dart
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';

class CameraService {
  final ImagePicker _picker = ImagePicker();

  /// Request camera permission
  Future<bool> requestCameraPermission() async {
    try {
      print(' Requesting camera permission...');
      final status = await Permission.camera.request();

      if (status.isDenied) {
        print('Camera permission denied');
        return false;
      } else if (status.isGranted) {
        print('Camera permission granted');
        return true;
      } else if (status.isPermanentlyDenied) {
        print(' Camera permission permanently denied. Opening app settings...');
        openAppSettings();
        return false;
      }

      return status.isGranted;
    } catch (e) {
      print(' Error requesting camera permission: $e');
      return false;
    }
  }

  /// Request storage permission
  Future<bool> requestStoragePermission() async {
    try {
      print(' Requesting storage permission...');
      final status = await Permission.storage.request();

      if (status.isDenied) {
        print(' Storage permission denied');
        return false;
      } else if (status.isGranted) {
        print(' Storage permission granted');
        return true;
      } else if (status.isPermanentlyDenied) {
        print('️ Storage permission permanently denied. Opening app settings...');
        openAppSettings();
        return false;
      }

      return status.isGranted;
    } catch (e) {
      print(' Error requesting storage permission: $e');
      return false;
    }
  }

  /// Request photos permission (iOS 14+)
  Future<bool> requestPhotosPermission() async {
    try {
      print(' Requesting photos permission...');
      final status = await Permission.photos.request();

      if (status.isDenied) {
        print(' Photos permission denied');
        return false;
      } else if (status.isGranted) {
        print(' Photos permission granted');
        return true;
      }

      return status.isGranted;
    } catch (e) {
      print(' Error requesting photos permission: $e');
      return false;
    }
  }

  /// Check if camera permission is granted
  Future<bool> isCameraPermissionGranted() async {
    final status = await Permission.camera.status;
    return status.isGranted;
  }

  /// Check if storage permission is granted
  Future<bool> isStoragePermissionGranted() async {
    final status = await Permission.storage.status;
    return status.isGranted;
  }

  /// Capture image from camera
  /// Returns XFile on success, throws exception on failure
  Future<XFile?> captureImageFromCamera() async {
    try {
      print(' Opening camera...');

      // Request permission first
      final hasPermission = await requestCameraPermission();
      if (!hasPermission) {
        throw 'Camera permission denied. Please enable it in settings.';
      }

      // Capture image from camera
      final pickedFile = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85, // Compress to 85% quality
        preferredCameraDevice: CameraDevice.rear,
      );

      if (pickedFile == null) {
        print(' Image capture cancelled by user');
        return null;
      }

      print(' Image captured: ${pickedFile.path}');
      print(' File size: ${await _getFileSizeInKb(pickedFile.path)} KB');

      return pickedFile;
    } on Exception catch (e) {
      print(' Error capturing image: $e');
      throw 'Failed to capture image: $e';
    }
  }

  /// Pick image from gallery
  /// Returns XFile on success, throws exception on failure
  Future<XFile?> pickImageFromGallery() async {
    try {
      print('️ Opening gallery...');

      // Request storage permission
      final hasPermission = await requestStoragePermission();
      if (!hasPermission) {
        // Try photos permission for iOS 14+
        final hasPhotosPermission = await requestPhotosPermission();
        if (!hasPhotosPermission) {
          throw 'Storage permission denied. Please enable it in settings.';
        }
      }

      // Pick image from gallery
      final pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85, // Compress to 85% quality
      );

      if (pickedFile == null) {
        print(' Image selection cancelled by user');
        return null;
      }

      print(' Image selected: ${pickedFile.path}');
      print(' File size: ${await _getFileSizeInKb(pickedFile.path)} KB');

      return pickedFile;
    } on Exception catch (e) {
      print(' Error picking image: $e');
      throw 'Failed to pick image: $e';
    }
  }

  /// Pick multiple images from gallery
  /// Returns list of XFiles on success
  Future<List<XFile>?> pickMultipleImages() async {
    try {
      print(' Opening gallery for multiple selection...');

      // Request storage permission
      final hasPermission = await requestStoragePermission();
      if (!hasPermission) {
        // Try photos permission for iOS 14+
        final hasPhotosPermission = await requestPhotosPermission();
        if (!hasPhotosPermission) {
          throw 'Storage permission denied. Please enable it in settings.';
        }
      }

      // Pick multiple images
      final pickedFiles = await _picker.pickMultiImage(
        imageQuality: 85,
      );

      if (pickedFiles.isEmpty) {
        print(' Image selection cancelled by user');
        return null;
      }

      print(' Selected ${pickedFiles.length} images');

      for (int i = 0; i < pickedFiles.length; i++) {
        final size = await _getFileSizeInKb(pickedFiles[i].path);
        print('   Image ${i + 1}: ${pickedFiles[i].path} ($size KB)');
      }

      return pickedFiles;
    } on Exception catch (e) {
      print(' Error picking multiple images: $e');
      throw 'Failed to pick images: $e';
    }
  }

  /// Capture video from camera
  Future<XFile?> captureVideoFromCamera() async {
    try {
      print(' Opening camera for video...');

      // Request permission
      final hasPermission = await requestCameraPermission();
      if (!hasPermission) {
        throw 'Camera permission denied. Please enable it in settings.';
      }

      // Capture video
      final pickedFile = await _picker.pickVideo(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.rear,
      );

      if (pickedFile == null) {
        print(' Video capture cancelled by user');
        return null;
      }

      print(' Video captured: ${pickedFile.path}');

      return pickedFile;
    } on Exception catch (e) {
      print(' Error capturing video: $e');
      throw 'Failed to capture video: $e';
    }
  }

  /// Pick video from gallery
  /// Returns XFile on success
  Future<XFile?> pickVideoFromGallery() async {
    try {
      print(' Opening gallery for video...');

      // Request storage permission
      final hasPermission = await requestStoragePermission();
      if (!hasPermission) {
        throw 'Storage permission denied. Please enable it in settings.';
      }

      // Pick video
      final pickedFile = await _picker.pickVideo(
        source: ImageSource.gallery,
      );

      if (pickedFile == null) {
        print(' Video selection cancelled by user');
        return null;
      }

      print(' Video selected: ${pickedFile.path}');

      return pickedFile;
    } on Exception catch (e) {
      print(' Error picking video: $e');
      throw 'Failed to pick video: $e';
    }
  }

  /// Get file size in KB
  Future<double> _getFileSizeInKb(String filePath) async {
    try {
      final file = File(filePath);
      final bytes = await file.length();
      return bytes / 1024; // Convert to KB
    } catch (e) {
      print(' Could not get file size: $e');
      return 0;
    }
  }

  /// Get file size as formatted string
  Future<String> getFileSizeString(String filePath) async {
    try {
      final file = File(filePath);
      final bytes = await file.length();

      if (bytes < 1024) {
        return '$bytes B';
      } else if (bytes < 1024 * 1024) {
        return '${(bytes / 1024).toStringAsFixed(2)} KB';
      } else {
        return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
      }
    } catch (e) {
      return 'Unknown';
    }
  }

  /// Check if file exists
  Future<bool> fileExists(String filePath) async {
    try {
      final file = File(filePath);
      return await file.exists();
    } catch (e) {
      print(' Error checking file: $e');
      return false;
    }
  }

  /// Delete file
  Future<bool> deleteFile(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
        print(' File deleted: $filePath');
        return true;
      }
      return false;
    } catch (e) {
      print(' Error deleting file: $e');
      return false;
    }
  }

  /// Get image metadata (if available)
  Future<Map<String, String>> getImageMetadata(String filePath) async {
    try {
      final file = File(filePath);
      final stat = await file.stat();

      return {
        'path': filePath,
        'size': await getFileSizeString(filePath),
        'lastModified': stat.modified.toString(),
        'exists': (await file.exists()).toString(),
      };
    } catch (e) {
      print(' Error getting metadata: $e');
      return {};
    }
  }

  /// Copy file to destination
  Future<bool> copyFile(String sourcePath, String destPath) async {
    try {
      final sourceFile = File(sourcePath);
      await sourceFile.copy(destPath);
      print('File copied from $sourcePath to $destPath');
      return true;
    } catch (e) {
      print(' Error copying file: $e');
      return false;
    }
  }

  /// Open app settings
  Future<bool> openAppSettings() async {
    try {
      return await openAppSettings();
    } catch (e) {
      print(' Error opening app settings: $e');
      return false;
    }
  }
}