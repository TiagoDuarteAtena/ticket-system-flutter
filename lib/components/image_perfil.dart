import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:typed_data';

import 'package:shared_preferences/shared_preferences.dart';

class NetworkImageFromApi extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;

  const NetworkImageFromApi({
    Key? key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  }) : super(key: key);

Future<Uint8List> fetchImageBytes(String url, {int retries = 3, int delaySeconds = 2}) async {
  final uri = Uri.parse(url);
  int attempt = 0;

  while (attempt < retries) {
    attempt++;
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null) throw Exception('Token não encontrado');

      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          // 'Accept': 'application/json',
        },
      );
      print('Resposta recebida com status: ${response.statusCode} (tentativa $attempt)');

      if (response.statusCode == 200) {
        return response.bodyBytes;
      } else {
        throw Exception('Erro HTTP: ${response.statusCode}');
      }
    } catch (e, stackTrace) {
      print('Erro na tentativa $attempt: $e');
      if (attempt >= retries) {
        rethrow; // acabou as tentativas, lança o erro
      }
      await Future.delayed(Duration(seconds: delaySeconds)); // espera antes da próxima tentativa
    }
  }
  throw Exception('Falha inesperada ao buscar imagem');
}


  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List>(
      future: fetchImageBytes(imageUrl),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return const Icon(Icons.broken_image, size: 40, color: Colors.grey);
        } else if (snapshot.hasData) {
          return Image.memory(
            snapshot.data!,
            width: width,
            height: height,
            fit: fit,
          );
        } else {
          return const Icon(Icons.image_not_supported);
        }
      },
    );
  }
}
