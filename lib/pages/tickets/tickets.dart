import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ticket_system/components/badge_status.dart';
import 'package:ticket_system/components/menu_user.dart';
import 'package:ticket_system/utils/auth_service.dart';
import '../../models/ticket.dart';

class TicketsPage extends StatefulWidget {
  const TicketsPage({super.key});

  @override
  State<TicketsPage> createState() => _TicketsPageState();
}

class _TicketsPageState extends State<TicketsPage> {
  List<Ticket> tickets = [];
  int currentPage = 1;
  int totalPages = 1;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    fetchTickets();
  }

  Future<void> fetchTickets([int page = 1]) async {
    setState(() {
      isLoading = true;
    });

    try {
      final apiUrl = dotenv.env['API_URL'];

      if (apiUrl == null || apiUrl.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('API_URL não está definido no .env')),
        );
        return;
      }

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      final url = Uri.parse('$apiUrl/tickets/?page=$page');

      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token', // ← Adiciona o token aqui
          'Accept': 'application/json', // ← Garante que quer JSON de volta
        },
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final List<dynamic> data = json['data'];
        final List<Ticket> loadedTickets = data
            .map((item) => Ticket.fromJson(item))
            .toList();

        setState(() {
          tickets = loadedTickets;
          currentPage = json['current_page'];
          totalPages = json['last_page'];
        });
      }
    } catch (e) {
      print('Erro ao buscar tickets: $e');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Widget buildTicketItem(Ticket ticket) {
    final textColor = Theme.of(context).colorScheme.onSecondary;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 24),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () async {
          final result = await Navigator.pushNamed(
            context,
            '/details-ticket',
            arguments: ticket.id,
          );

          if (result == true) {
            fetchTickets();
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                ticket.subject,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 8),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'Cliente: ',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    TextSpan(
                      text: ticket.clientName,
                      style: TextStyle(color: textColor),
                    ),
                  ],
                ),
              ),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'Supporter: ',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    TextSpan(
                      text: ticket.supporterName ?? "Without supporter",
                      style: TextStyle(
                        color: ticket.supporterName == null
                            ? Colors.red
                            : Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              StatusBadge(ticket.status),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildPaginationControls() {
    return Container(
      
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
             Colors.transparent, 
             Colors.black.withAlpha((0.9 * 255).round()),
          ],
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          ElevatedButton(
            onPressed: currentPage > 1
                ? () => fetchTickets(currentPage - 1)
                : null,
            child: const Text('Anterior'),
          ),
          Text(
            'Página $currentPage de $totalPages',
            style: TextStyle(color: Theme.of(context).colorScheme.onSecondary),
          ),
          ElevatedButton(
            onPressed: currentPage < totalPages
                ? () => fetchTickets(currentPage + 1)
                : null,
            child: const Text('Próxima'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tickets'),
        actions: [if (user != null) MyCascadingMenu(user.role)],
      ),

      /* backgroundColor: Theme.of(context).colorScheme.primaryContainer, */
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                    itemCount: tickets.length,
                    itemBuilder: (context, index) {
                      return buildTicketItem(tickets[index]);
                    },
                  ),
                ),
              /*   const SizedBox(height: 10), */
                SafeArea(
                  child: Column(
                    children: [
                      buildPaginationControls(),
                      // outros widgets...
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
