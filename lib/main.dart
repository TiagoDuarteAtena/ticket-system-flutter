// main.dart
import 'package:flutter/material.dart';
import 'package:ticket_system/pages/not_authorized.dart';
import 'package:ticket_system/pages/tickets/create_ticket.dart';
import 'package:ticket_system/pages/tickets/show_ticket.dart';
import 'package:ticket_system/pages/users/show_user.dart';
import 'package:ticket_system/pages/users/users.dart';
import 'package:ticket_system/themes/theme_data.dart';
import 'package:ticket_system/utils/auth_service.dart';
import 'pages/home.dart';
import 'pages/auths/login.dart';
import 'pages/tickets/tickets.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized(); //para receber os token
  await dotenv.load(fileName: ".env"); //para ler o .env
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Meu App Flutter',
      theme: myTheme,
      initialRoute: '/',
      routes: {
        '/': (context) => const HomePage(),
        '/login': (context) => const LoginPage(),
        '/tickets': (context) => const TicketsPage(),
        '/tickets/create': (context) => const CreateTicketPage(),
        '/details-ticket': (context) {
          final ticketId = ModalRoute.of(context)!.settings.arguments as int;
          return ShowTicketPage(ticketId: ticketId);
        },
        '/users': (context) {
          final isAdmin = checkIfUserIsAdmin();

          if (!isAdmin) {
            return const NotAuthorizedPage();
          }

          return const UsersPage();
        },
        '/details-user': (context) {
          final userId = ModalRoute.of(context)!.settings.arguments as int;
          return ShowUserPage(userId: userId);
        },
      },
    );
  }
}
