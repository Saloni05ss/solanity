import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';

class CloudinaryService {
  // ⚠️ Replace with YOUR Cloudinary credentials
  static const String _cloudName = 'dhd3pumjd';
  static const String _uploadPreset = 'solanity';
  // Upload preset must be "Unsigned" in Cloudinary Dashboard → Settings → Upload → Upload presets

  static Future<String?> uploadImage(File imageFile) async {
    try {
      final uri = Uri.parse(
        'https://api.cloudinary.com/v1_1/$_cloudName/image/upload',
      );

      // MultipartRequest means we are sending a file (not just text)
      final request = http.MultipartRequest('POST', uri);

      // Attach the image file to the request
      request.files.add(
        await http.MultipartFile.fromPath('file', imageFile.path),
      );

      // Tell Cloudinary which upload preset to use (must be Unsigned)
      request.fields['upload_preset'] = _uploadPreset;

      // Optional: organise uploaded images into a folder on Cloudinary
      request.fields['folder'] = 'profile_pictures';

      // Send the request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // secure_url is the HTTPS link to the uploaded image
        return data['secure_url'] as String?;
      } else {
        print('Cloudinary error: ${response.statusCode} ${response.body}');
        return null;
      }
    } catch (e) {
      print('Cloudinary upload failed: $e');
      return null;
    }
  }
}