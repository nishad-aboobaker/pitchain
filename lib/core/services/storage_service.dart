import 'dart:io';
import 'package:cloudinary_public/cloudinary_public.dart';
import '../config/cloudinary_config.dart';

class StorageService {
  late final CloudinaryPublic _cloudinary;

  StorageService() {
    _cloudinary = CloudinaryPublic(
      CloudinaryConfig.cloudName,
      CloudinaryConfig.uploadPreset,
      cache: false,
    );
  }

  /// Upload image and return download URL
  Future<String> uploadImage(File imageFile, String path) async {
    try {
      // Validate file size
      final fileSize = await imageFile.length();
      if (fileSize > CloudinaryConfig.maxImageSizeBytes) {
        throw 'Image size exceeds ${CloudinaryConfig.maxImageSizeBytes ~/ (1024 * 1024)}MB limit';
      }

      // Upload to Cloudinary
      CloudinaryResponse response = await _cloudinary.uploadFile(
        CloudinaryFile.fromFile(
          imageFile.path,
          folder: CloudinaryConfig.bookingImagesFolder,
          resourceType: CloudinaryResourceType.Image,
        ),
      );

      // Return the secure URL
      return response.secureUrl;
    } catch (e) {
      throw 'Failed to upload image: ${e.toString()}';
    }
  }

  /// Upload multiple images
  Future<List<String>> uploadMultipleImages(List<File> imageFiles, String path) async {
    try {
      List<String> downloadUrls = [];
      for (File imageFile in imageFiles) {
        String url = await uploadImage(imageFile, path);
        downloadUrls.add(url);
      }
      return downloadUrls;
    } catch (e) {
      throw 'Failed to upload images: ${e.toString()}';
    }
  }

  /// Delete image from Cloudinary
  /// Note: Deletion requires signed API calls, which need API secret
  /// For unsigned uploads, deletion should be done via Cloudinary dashboard
  /// or by implementing a backend service with API secret
  Future<void> deleteImage(String imageUrl) async {
    // Note: Cloudinary unsigned uploads don't support deletion via SDK
    // Options:
    // 1. Implement backend service with API secret for deletion
    // 2. Use Cloudinary dashboard to manage images
    // 3. Set up auto-deletion rules in Cloudinary settings
    throw 'Image deletion requires backend implementation with API secret. Please use Cloudinary dashboard to delete images.';
  }
}
