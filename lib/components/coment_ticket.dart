// widgets/comment_input_section.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class CommentInputSection extends StatefulWidget {
  final int ticketId;
  final VoidCallback onCommentSubmitted;

  const CommentInputSection({
    super.key,
    required this.ticketId,
    required this.onCommentSubmitted,
  });

  @override
  State<CommentInputSection> createState() => _CommentInputSectionState();
}

class _CommentInputSectionState extends State<CommentInputSection> {
  final TextEditingController _commentController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> submitComment() async {
    final message = _commentController.text.trim();
    if (message.isEmpty) return;

    setState(() => _isSubmitting = true);

    final apiUrl = dotenv.env['API_URL'];
    if (apiUrl == null || apiUrl.isEmpty) {
      throw Exception('API_URL não definido');
    }

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    if (token == null) throw Exception('Token não encontrado');

    final url = Uri.parse('$apiUrl/tickets/${widget.ticketId}/responses');

    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({"ticket_id":widget.ticketId, 'message': message}),
    );

    setState(() => _isSubmitting = false);

    if (response.statusCode == 201 || response.statusCode == 200) {
      _commentController.clear();
      widget.onCommentSubmitted(); // notifica o pai (ShowTicketPage)
    } else {
       if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao comentar: ${response.statusCode}',),
        backgroundColor: Colors.red,),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 32),
        TextField(
          controller: _commentController,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'Escreve o teu comentário...',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            icon: const Icon(Icons.chat),
            label: _isSubmitting
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Coment Ticket'),
            onPressed: _isSubmitting ? null : submitComment,
          ),
        ),
      ],
    );
  }
}
