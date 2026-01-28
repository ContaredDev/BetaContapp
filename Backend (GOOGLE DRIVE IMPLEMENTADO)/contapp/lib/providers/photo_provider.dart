import 'dart:io';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mime/mime.dart';
import 'package:http_parser/http_parser.dart';

class PhotoUploadProvider extends ChangeNotifier {
  bool _isUploading = false;
  bool get isUploading => _isUploading;

  Future<String?> uploadReceiptPhoto(File imageFile) async {
    _isUploading = true;
    notifyListeners();

    final uri = Uri.parse("http://localhost:5000/api/receipt/upload-photo");
    final request = http.MultipartRequest('POST', uri);

    final mimeType = lookupMimeType(imageFile.path) ?? 'image/jpeg';
    final mediaType = MediaType.parse(mimeType);

    request.files.add(await http.MultipartFile.fromPath(
      'photo',
      imageFile.path,
      contentType: mediaType,
    ));

    try {
      final response = await request.send();
      final responseData = await http.Response.fromStream(response);
      final data = jsonDecode(responseData.body);

      _isUploading = false;
      notifyListeners();

      if (response.statusCode == 200 && data['success']) {
        return data['url'];
      } else {
        return null;
      }
    } catch (e) {
      _isUploading = false;
      notifyListeners();
      return null;
    }
  }
}
