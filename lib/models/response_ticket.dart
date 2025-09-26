class TicketResponse {
  final int id;
  final int ticketId;
  final int userId;
  final String message;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String userName;


  TicketResponse({
    required this.id,
    required this.ticketId,
    required this.userId,
    required this.message,
    required this.createdAt,
    required this.updatedAt,
    required this.userName,

  });

  factory TicketResponse.fromJson(Map<String, dynamic> json) {
    return TicketResponse(
      id: json['id'],
      ticketId: json['ticket_id'],
      userId: json['user_id'],
      message: json['message'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      userName: json['user']['name']
    );
  }
}