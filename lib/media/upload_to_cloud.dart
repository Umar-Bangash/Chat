import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

Future<String?> uploadVoiceToCloudinary(File audioFile) async {
  const cloudName = 'dbyfumetq';
  const uploadPreset = 'flutter_upload';

  final uri = Uri.parse(
    'https://api.cloudinary.com/v1_1/$cloudName/video/upload',
  );

  final request =
      http.MultipartRequest('POST', uri)
        ..fields['upload_preset'] = uploadPreset
        ..files.add(await http.MultipartFile.fromPath('file', audioFile.path));

  final response = await request.send();

  if (response.statusCode == 200) {
    final resData = jsonDecode(await response.stream.bytesToString());
    return resData['secure_url']; // This is the audio URL
  } else {
    print('Cloudinary Upload Failed: ${response.statusCode}');
    return null;
  }
}
