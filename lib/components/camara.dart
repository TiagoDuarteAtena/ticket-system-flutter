import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart'; // se usa dotenv

class CameraButton extends StatefulWidget {
  final String uploadEndpoint;
  final double previewSize;

  const CameraButton({
    Key? key,
    required this.uploadEndpoint,
    this.previewSize = 100,
  }) : super(key: key);

  @override
  _CameraButtonState createState() => _CameraButtonState();
}

class _CameraButtonState extends State<CameraButton> {
  final ImagePicker _picker = ImagePicker();
  XFile? _pickedFile;
  bool _uploading = false;
  String? _uploadResult;

  Future<void> _takePhoto() async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 80,
      );
      if (photo == null) return;
      setState(() {
        _pickedFile = photo;
        _uploadResult = null;
      });
    } catch (e) {
      print('Erro ao abrir câmara: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Erro ao abrir a câmara: $e')));
    }
  }

  Future<void> _chooseFromGallery() async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 80,
      );
      if (photo == null) return;
      setState(() {
        _pickedFile = photo;
        _uploadResult = null;
      });
    } catch (e) {
      print('Erro ao abrir galeria: $e');
    }
  }

  Future<void> _uploadPhoto() async {
    if (_pickedFile == null) return;

    setState(() => _uploading = true);
    try {
      print(_pickedFile);
      final apiUrl = dotenv.env['API_URL'];
      if (apiUrl == null || apiUrl.isEmpty) {
        throw Exception('API_URL não definido');
      }

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      if (token == null) throw Exception('Token não encontrado');

      // Endpoint completo para o upload
      final uri = Uri.parse(widget.uploadEndpoint);

      // Criação do request Multipart
      final multipartRequest = http.MultipartRequest('POST', uri);

      // Headers
      multipartRequest.headers.addAll({
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      });

      // Adicionar o ficheiro
      final file = File(_pickedFile!.path);
      final multipartFile = await http.MultipartFile.fromPath(
        'photo', // <-- tem que bater com o nome esperado pelo backend
        file.path,
        filename: _pickedFile!.name,
      );
      multipartRequest.files.add(multipartFile);

      // Enviar
      final streamedResponse = await multipartRequest.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (!mounted) return;

      if (response.statusCode == 200 || response.statusCode == 201) {
        Navigator.pop(context, true);
      } else {
        print('Erro ao fazer upload: ${response.statusCode}');
        print('Resposta: ${response.body}');
      }
    } catch (e, stackTrace) {
      print('Erro ao fazer upload: $e');
      print(stackTrace);
    }
  }

  Widget _buildPreview() {
    if (_pickedFile == null) {
      return Container(
        width: widget.previewSize,
        height: widget.previewSize,
        color: Colors.grey[200],
        child: Icon(
          Icons.camera_alt,
          size: widget.previewSize * 0.5,
          color: Colors.grey,
        ),
      );
    } else {
      return Image.file(
        File(_pickedFile!.path),
        width: widget.previewSize,
        height: widget.previewSize,
        fit: BoxFit.cover,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildPreview(),
        const SizedBox(height: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton.icon(
              onPressed: _takePhoto,
              icon: Icon(Icons.camera_alt),
              label: Text('Câmara'),
            ),
            const SizedBox(width: 8),
            ElevatedButton.icon(
              onPressed: _chooseFromGallery,
              icon: Icon(Icons.photo_library),
              label: Text('Galeria'),
            ),
            const SizedBox(width: 8),
            ElevatedButton.icon(
              onPressed: (_pickedFile != null && !_uploading)
                  ? _uploadPhoto
                  : null,
              icon: _uploading
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(Icons.cloud_upload),
              label: Text('Enviar'),
            ),
          ],
        ),
        if (_uploadResult != null) ...[
          const SizedBox(height: 8),
          Text(_uploadResult!, style: TextStyle(color: Colors.black87)),
        ],
      ],
    );
  }
}
