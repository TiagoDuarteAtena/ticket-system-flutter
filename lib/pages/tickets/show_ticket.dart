import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ticket_system/components/badge_status.dart';
import 'package:ticket_system/components/coment_ticket.dart';
import 'package:ticket_system/components/menu_user.dart';

import 'package:ticket_system/components/responses_ticket.dart';
import 'package:ticket_system/pages/tickets/edit_ticket.dart';
import 'package:ticket_system/utils/auth_service.dart';
import '../../models/ticket.dart';

class ShowTicketPage extends StatefulWidget {
  final int ticketId;

  const ShowTicketPage({super.key, required this.ticketId});

  @override
  State<ShowTicketPage> createState() => _ShowTicketPageState();
}

class _ShowTicketPageState extends State<ShowTicketPage> {
  late Future<Ticket> _futureTicket;
  bool _wasUpdated = false;

  @override
  void initState() {
    super.initState();
    _futureTicket = fetchTicket();
  }

  Future<Ticket> fetchTicket() async {
    final apiUrl = dotenv.env['API_URL'];
    if (apiUrl == null || apiUrl.isEmpty) {
      throw Exception('API_URL não definido');
    }

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    if (token == null) throw Exception('Token não encontrado');

    final url = Uri.parse('$apiUrl/tickets/${widget.ticketId}');

    final response = await http.get(
      url,
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return Ticket.fromJson(json);
    } else {
      throw Exception('Erro ao carregar ticket: ${response.statusCode}');
    }
  }

  void _reloadTicket() {
    setState(() {
      _futureTicket = fetchTicket();
    });
  }

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSecondary;
    final user = AuthService.currentUser;

    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context, _wasUpdated);
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Details Ticket'),
          actions: [if (user != null) MyCascadingMenu(user.role)],
        ),
        body: FutureBuilder<Ticket>(
          future: _futureTicket,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text('Erro: ${snapshot.error}'));
            } else if (!snapshot.hasData) {
              return const Center(child: Text('Ticket não encontrado.'));
            }

            final ticket = snapshot.data!;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(45),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      ElevatedButton(
                        onPressed: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  EditTicketPage(ticketId: ticket.id),
                            ),
                          );

                          if (result == true) {
                            _wasUpdated = true;

                            setState(() {
                              _futureTicket = fetchTicket();
                            });
                          }
                        },
                        child: const Text('Editar Ticket'),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  Text(
                    ticket.subject,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Descrição:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  Text(
                    ticket.description,
                    style: const TextStyle(color: Colors.black87),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Cliente: ',
                    style: TextStyle(
                      color: Colors.black87,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    ticket.clientName,
                    style: const TextStyle(color: Colors.black87),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Supporter:',
                    style: TextStyle(
                      color: Colors.black87,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    ticket.supporterName ?? "Without supporter",
                    style: TextStyle(
                      color: ticket.supporterName == null
                          ? Colors.red
                          : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 12),
                  StatusBadge(ticket.status),

                  // --- Respostas ---
                  const SizedBox(height: 24),
                  TicketResponsesSection(responses: ticket.responses),

                  const SizedBox(height: 32),

                  // --- Comentar ---
                  CommentInputSection(
                    ticketId: ticket.id,
                    onCommentSubmitted: _reloadTicket,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
