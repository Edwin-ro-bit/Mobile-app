import 'dart:io';
import 'package:http/http.dart' as http;

/// Service for uploading images to Cloudinary
class CloudinaryService {
  // Cloudinary credentials
  static const String _cloudName = 'dqh4hrurl';
  static const String _uploadPreset = 'iringatrade-preset';

  /// Upload image to Cloudinary and return the secure URL
  ///
  /// [imageFile] - The image file to upload
  ///
  /// Returns the secure HTTPS URL of the uploaded image
  static Future<String> uploadImage(File imageFile) async {
    try {
      if (!await imageFile.exists()) {
        throw Exception('Image file does not exist: ${imageFile.path}');
      }

      // Create multipart request
      final uri = Uri.parse(
        'https://api.cloudinary.com/v1_1/$_cloudName/image/upload',
      );

      final request = http.MultipartRequest('POST', uri)
        ..fields['upload_preset'] = _uploadPreset
        ..fields['folder'] = 'marketplace/listings'
        ..files.add(await http.MultipartFile.fromPath('file', imageFile.path));

      final response = await request.send();
      final responseData = await response.stream.toBytes();
      final responseString = String.fromCharCodes(responseData);

      if (response.statusCode == 200) {
        // Parse JSON response to get secure_url
        final jsonResponse = _parseCloudinaryResponse(responseString);
        final imageUrl = jsonResponse['secure_url'] as String?;

        if (imageUrl == null || imageUrl.isEmpty) {
          throw Exception('No image URL in Cloudinary response');
        }

        return imageUrl;
      } else {
        final error = _parseCloudinaryResponse(responseString);
        throw Exception(
          'Upload failed: ${error['error']?['message'] ?? 'Unknown error'}',
        );
      }
    } catch (e) {
      throw Exception('Failed to upload image to Cloudinary: $e');
    }
  }

  /// Parse Cloudinary JSON response
  static Map<String, dynamic> _parseCloudinaryResponse(String responseBody) {
    try {
      // Simple JSON parsing without external dependencies
      // In production, consider using jsonDecode from dart:convert
      final jsonStart = responseBody.indexOf('{');
      final jsonEnd = responseBody.lastIndexOf('}') + 1;

      if (jsonStart == -1 || jsonEnd == 0) {
        throw Exception('Invalid JSON response');
      }

      final jsonString = responseBody.substring(jsonStart, jsonEnd);

      // Extract secure_url using regex
      final urlRegex = RegExp(r'"secure_url":"([^"]+)"');
      final urlMatch = urlRegex.firstMatch(jsonString);

      if (urlMatch != null) {
        return {'secure_url': urlMatch.group(1)};
      }

      return {};
    } catch (_) {
      return {};
    }
  }
}
