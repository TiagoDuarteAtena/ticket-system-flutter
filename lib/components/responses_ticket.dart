import 'package:flutter/material.dart';
import 'package:ticket_system/models/response_ticket.dart';


class TicketResponsesSection extends StatelessWidget {
  final List<TicketResponse>? responses;

  const TicketResponsesSection({super.key, required this.responses});

  @override
  Widget build(BuildContext context) {
    if (responses == null || responses!.isEmpty) {
      return const Text(
        'Sem respostas disponíveis.',
        style: TextStyle(color: Colors.black54),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        const Text(
          'Respostas:',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 12),
        ...responses!.map(
          (response) => Card(
            margin: const EdgeInsets.symmetric(vertical: 8),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    response.message,
                    style: const TextStyle(color: Colors.black87),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        response.userName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black54,
                        ),
                      ),
                      Text(
                        '${response.createdAt.day}/${response.createdAt.month}/${response.createdAt.year} ${response.createdAt.hour}:${response.createdAt.minute.toString().padLeft(2, '0')}',
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
