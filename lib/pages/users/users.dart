import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:ticket_system/components/menu_user.dart';
import 'package:ticket_system/utils/auth_service.dart';

import '../../models/user.dart';

class UsersPage extends StatefulWidget {
  const UsersPage({super.key});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  List<User> users = [];
  int currentPage = 1;
  int totalPages = 1;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    fetchUsers();
  }

  Future<void> fetchUsers([int page = 1]) async {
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

      final url = Uri.parse('$apiUrl/users/?page=$page');
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final List<dynamic> data = json['data'];
        final List<User> loadedUsers = data
            .map((item) => User.fromJson(item))
            .toList();

        setState(() {
          users = loadedUsers;
          currentPage = json['current_page'];
          totalPages = json['last_page'];
        });
      }
    } catch (e) {
      print('Erro: $e');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Widget buildUserItem(User user) {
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
            '/details-user',
            arguments: user.id,
          );

          if (result == true) {
            fetchUsers();
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user.name,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 4),
              Text('ID: ${user.id}', style: TextStyle(color: textColor)),
              Text('Email: ${user.email}', style: TextStyle(color: textColor)),
              Text('Função: ${user.role}', style: TextStyle(color: textColor)),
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
            Theme.of(
              context,
            ).colorScheme.surface.withAlpha(0), // transparente no topo
            Theme.of(context).colorScheme.surface.withAlpha(
              230,
            ), // quase opaco embaixo (230/255 ≈ 0.9)
          ],
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          ElevatedButton(
            onPressed: currentPage > 1
                ? () => fetchUsers(currentPage - 1)
                : null,
            child: const Text('Anterior'),
          ),
          Text(
            'Página $currentPage de $totalPages',
            style: TextStyle(color: Theme.of(context).colorScheme.onSecondary),
          ),
          ElevatedButton(
            onPressed: currentPage < totalPages
                ? () => fetchUsers(currentPage + 1)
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
        title: const Text('Users'),
        actions: [if (user != null) MyCascadingMenu(user.role)],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                    itemCount: users.length,
                    itemBuilder: (context, index) =>
                        buildUserItem(users[index]),
                  ),
                ),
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
