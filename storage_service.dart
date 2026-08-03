import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';

class StorageService {
  final FirebaseStorage _firebaseStorage = FirebaseStorage.instance;

  /// Upload a single image for a listing
  /// Returns the download URL of the uploaded image
  Future<String> uploadListingImage({
    required String listingId,
    required File imageFile,
    required int imageIndex,
  }) async {
    try {
      // Validate file exists and is readable
      if (!await imageFile.exists()) {
        throw Exception('Image file does not exist: ${imageFile.path}');
      }

      // Sanitize listingId - remove special characters
      final sanitizedListingId = listingId.replaceAll(
        RegExp(r'[^a-zA-Z0-9_-]'),
        '',
      );
      final fileName =
          '${sanitizedListingId}_${DateTime.now().millisecondsSinceEpoch}_$imageIndex.jpg';

      // Use simpler path structure
      final ref = _firebaseStorage.ref().child('listings/$fileName');

      // Upload file
      await ref.putFile(
        imageFile,
        SettableMetadata(
          contentType: 'image/jpeg',
          customMetadata: {'listingId': sanitizedListingId},
        ),
      );

      // Get download URL
      final downloadUrl = await ref.getDownloadURL();

      return downloadUrl;
    } catch (e) {
      throw Exception('Failed to upload listing image: $e');
    }
  }

  /// Upload multiple images for a listing
  /// Returns list of download URLs
  Future<List<String>> uploadListingImages({
    required String listingId,
    required List<File> imageFiles,
  }) async {
    try {
      final List<String> downloadUrls = [];

      for (int i = 0; i < imageFiles.length; i++) {
        final url = await uploadListingImage(
          listingId: listingId,
          imageFile: imageFiles[i],
          imageIndex: i,
        );
        downloadUrls.add(url);
      }

      return downloadUrls;
    } catch (e) {
      throw Exception('Failed to upload listing images: $e');
    }
  }

  /// Upload user profile photo
  /// Returns the download URL
  Future<String> uploadProfilePhoto({
    required String userId,
    required File photoFile,
  }) async {
    try {
      if (!await photoFile.exists()) {
        throw Exception('Photo file does not exist: ${photoFile.path}');
      }

      // Sanitize userId
      final sanitizedUserId = userId.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '');
      final fileName =
          '${sanitizedUserId}_profile_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = _firebaseStorage.ref().child('profiles/$fileName');

      await ref.putFile(photoFile, SettableMetadata(contentType: 'image/jpeg'));

      final downloadUrl = await ref.getDownloadURL();

      return downloadUrl;
    } catch (e) {
      throw Exception('Failed to upload profile photo: $e');
    }
  }

  /// Upload a chat message image
  /// Returns the download URL
  Future<String> uploadChatImage({
    required String chatRoomId,
    required File imageFile,
  }) async {
    try {
      if (!await imageFile.exists()) {
        throw Exception('Chat image file does not exist: ${imageFile.path}');
      }

      // Sanitize chatRoomId
      final sanitizedChatRoomId = chatRoomId.replaceAll(
        RegExp(r'[^a-zA-Z0-9_-]'),
        '',
      );
      final fileName =
          '${sanitizedChatRoomId}_msg_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = _firebaseStorage.ref().child('chats/$fileName');

      await ref.putFile(imageFile, SettableMetadata(contentType: 'image/jpeg'));

      final downloadUrl = await ref.getDownloadURL();

      return downloadUrl;
    } catch (e) {
      throw Exception('Failed to upload chat image: $e');
    }
  }

  /// Delete an image from Firebase Storage
  Future<void> deleteImage(String imageUrl) async {
    try {
      final ref = _firebaseStorage.refFromURL(imageUrl);
      await ref.delete();
    } catch (e) {
      throw Exception('Failed to delete image: $e');
    }
  }

  /// Delete a listing folder and all its images
  Future<void> deleteListingImages(String listingId) async {
    try {
      final ref = _firebaseStorage.ref('listings/$listingId');
      final items = await ref.listAll();

      for (var file in items.items) {
        await file.delete();
      }
    } catch (e) {
      throw Exception('Failed to delete listing images: $e');
    }
  }

  /// Get upload progress stream for a single image
  /// Useful for showing upload progress to user
  Stream<int> uploadListingImageWithProgress({
    required String listingId,
    required File imageFile,
    required int imageIndex,
  }) async* {
    try {
      final fileName = 'listing_${listingId}_image_$imageIndex.jpg';
      final ref = _firebaseStorage.ref('listings/$listingId/$fileName');

      final task = ref.putFile(imageFile);

      // Listen to upload progress
      await for (final taskSnapshot in task.snapshotEvents) {
        final progress =
            (taskSnapshot.bytesTransferred / taskSnapshot.totalBytes * 100)
                .toInt();
        yield progress;
      }
    } catch (e) {
      throw Exception('Failed to upload listing image: $e');
    }
  }
}
