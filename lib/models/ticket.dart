import 'package:ticket_system/models/response_ticket.dart';

class Ticket {
  final int id;
  final String subject;
  final String description;
  final String status;
  final String clientName;
  final String? supporterName;
  final int? supporterId;
  
  final List<TicketResponse>? responses; // nullable

  Ticket({
    required this.id,
    required this.subject,
    required this.description,
    required this.status,
    required this.clientName,
    required this.supporterName,
    required this.supporterId,

    this.responses, // opcional
  });

  factory Ticket.fromJson(Map<String, dynamic> json) {
    return Ticket(
      id: json['id'],
      subject: json['subject'],
      description: json['description'],
      status: json['status'],
      clientName: json['client']['name'],
      supporterName: json['supporter'] != null ? json['supporter']['name'] : null,
      supporterId: json['supporter'] != null ? json['supporter']['id'] : null,

      responses: json['responses'] != null
          ? (json['responses'] as List<dynamic>)
              .map((e) => TicketResponse.fromJson(e))
              .toList()
          : null,
    );
  }
}