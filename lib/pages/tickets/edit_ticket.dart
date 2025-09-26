import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ticket_system/components/menu_user.dart';
import 'package:ticket_system/utils/auth_service.dart';

/* import '../../models/ticket.dart';
 */
class EditTicketPage extends StatefulWidget {
  final int ticketId;

  const EditTicketPage({required this.ticketId, super.key});

  @override
  _EditTicketPageState createState() => _EditTicketPageState();
}

class _EditTicketPageState extends State<EditTicketPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = true;

  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  String? _status;
  List<dynamic> _supporters = [];
  String? _supporterId;

  final List<String> statusOptions = [
    'aberto',
    'em progresso',
    'fechado',
    'resolvido',
  ];

  @override
  void initState() {
    super.initState();
    _loadTicketData();
  }

  Future<void> _loadTicketData() async {
    final apiUrl = dotenv.env['API_URL'];
    if (apiUrl == null || apiUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('API_URL não está definido no .env')),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    
    final url = Uri.parse('$apiUrl/tickets/${widget.ticketId}/edit');
    final response = await http.get(
      url,
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    if (!mounted) return;

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final ticket = data['ticket'];
      final supporters = data['supporters'];

      setState(() {
        _subjectController.text = ticket['subject'] ?? '';
        _descriptionController.text = ticket['description'] ?? '';
        _status = ticket['status'] ?? statusOptions.first;
        _supporterId = ticket['supporter_id']?.toString() ?? '';
        _supporters = supporters;
        _isLoading = false;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Erro ao carregar dados do ticket.'),
          backgroundColor: Colors.red,
        ),
      );
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _updateTicketData() async {
    if (!_formKey.currentState!.validate()) return;

    final apiUrl = dotenv.env['API_URL'];
    if (apiUrl == null || apiUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('API_URL não está definido no .env')),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    final url = Uri.parse('$apiUrl/tickets/${widget.ticketId}');

    Map<String, dynamic> body = {
      'subject': _subjectController.text,
      'description': _descriptionController.text,
      'status': _status,
      'supporter_id': _supporterId != null && _supporterId!.isNotEmpty
          ? int.tryParse(_supporterId!)
          : null,
    };

    // Remove supporter_id if null
    if (body['supporter_id'] == null) {
      body.remove('supporter_id');
    }

    final response = await http.put(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(body),
    );

    if (!mounted) return;
    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ticket atualizado com sucesso!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao atualizar o ticket.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Ticket'),
        actions: [if (user != null) MyCascadingMenu(user.role)],
      ),
      body: Padding(
        padding: const EdgeInsets.all(30),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Form(
                key: _formKey,
                child: ListView(
                  children: [
                    // Subject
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

                    const SizedBox(height: 16),

                    // Status Dropdown
                    if (user?.role != 'client') ...[
                      DropdownButtonFormField<String>(
                        initialValue: _status,
                        decoration: InputDecoration(
                          labelText: 'Status',
                          border: OutlineInputBorder(),
                          labelStyle: TextStyle(
                            color: Theme.of(context).colorScheme.onSecondary,
                          ),
                        ),
                        items: statusOptions
                            .map(
                              (status) => DropdownMenuItem(
                                value: status,
                                child: Text(status),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _status = value;
                            });
                          }
                        },
                        validator: (val) => val == null || val.isEmpty
                            ? 'Selecione o status'
                            : null,
                      ),
                      const SizedBox(height: 16),
                    ],
                    if (user?.role == 'admin') ...[
                      DropdownButtonFormField<String>(
                        initialValue:
                            (_supporterId != null &&
                                _supporters.any(
                                  (s) => s['id'].toString() == _supporterId,
                                ))
                            ? _supporterId
                            : null,
                        decoration: InputDecoration(
                          labelText: 'Supporter',
                          border: OutlineInputBorder(),
                          labelStyle: TextStyle(
                            color: Theme.of(context).colorScheme.onSecondary,
                          ),
                        ),
                        items: _supporters.map<DropdownMenuItem<String>>((
                          supporter,
                        ) {
                          return DropdownMenuItem<String>(
                            value: supporter['id'].toString(),
                            child: Text(supporter['name']),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _supporterId = value;
                          });
                        },
                        validator: (val) => val == null || val.isEmpty
                            ? 'Selecione um supporter'
                            : null,
                      ),
                    ],
                    const SizedBox(height: 24),

                    ElevatedButton(
                      onPressed: _updateTicketData,
                      child: const Text('Salvar'),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
