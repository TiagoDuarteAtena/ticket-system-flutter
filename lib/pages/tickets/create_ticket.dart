import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ticket_system/components/menu_user.dart';
import 'package:ticket_system/models/ticket.dart';
import 'package:ticket_system/utils/auth_service.dart';

class CreateTicketPage extends StatefulWidget {
  const CreateTicketPage({super.key});

  @override
  State<CreateTicketPage> createState() => _CreateTicketPageState();
}

class _CreateTicketPageState extends State<CreateTicketPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  bool _isLoading = false;

  Future<Ticket> createTicket() async {
    final apiUrl = dotenv.env['API_URL'];
    if (apiUrl == null || apiUrl.isEmpty) {
      throw Exception('API_URL não definido');
    }

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    if (token == null) throw Exception('Token não encontrado');

    final url = Uri.parse('$apiUrl/tickets');

    final body = jsonEncode({
      'subject': _subjectController.text.trim(),
      'description': _descriptionController.text.trim(),
    });

    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: body,
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final json = jsonDecode(response.body);
      final ticketJson = json['ticket'] ?? json;
      return Ticket.fromJson(ticketJson);
    } else {
      final error = jsonDecode(response.body);
      String message = 'Erro desconhecido';

      if (error.containsKey('message')) {
        message = error['message'];
      }

      if (error.containsKey('errors')) {
        final errors = error['errors'];
        if (errors is Map && errors.isNotEmpty) {
          final firstField = errors.keys.first;
          final firstMessage = errors[firstField]?.first;
          if (firstMessage != null && firstMessage.isNotEmpty) {
            message = firstMessage;
          }
        }
      }

      throw message;
    }
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final ticket = await createTicket();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Ticket ${ticket.subject} registado com sucesso!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pushNamedAndRemoveUntil(context, '/tickets', (route) => false);
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString()), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Ticket'),
        actions: [if (user != null) MyCascadingMenu(user.role)],
      ),
      body: Padding(
        padding: const EdgeInsets.all(30.0),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextFormField(
                        controller: _subjectController,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSecondary,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Subject',
                          border: OutlineInputBorder(),
                          labelStyle: TextStyle(
                            color: Theme.of(context).colorScheme.onSecondary,
                          ),
                        ),
                        validator: (val) => val == null || val.isEmpty
                            ? 'Campo obrigatório'
                            : null,
                      ),

                      const SizedBox(height: 16),

                      // Description
                      TextFormField(
                        controller: _descriptionController,
                        decoration: InputDecoration(
                          labelText: 'Description',
                          border: OutlineInputBorder(),
                          labelStyle: TextStyle(
                            color: Theme.of(context).colorScheme.onSecondary,
                          ),
                        ),
                        maxLines: 4,
                        validator: (val) => val == null || val.isEmpty
                            ? 'Campo obrigatório'
                            : null,
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: _submit,
                        child: const Text('Registar'),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
