import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ticket_system/components/camara.dart';
import 'package:ticket_system/components/image_perfil.dart';
import 'package:ticket_system/components/menu_user.dart';
import 'package:ticket_system/pages/users/edit_user.dart';
import 'package:ticket_system/utils/auth_service.dart';
import '../../models/user.dart'; // Seu modelo User

class ShowUserPage extends StatefulWidget {
  final int userId;

  const ShowUserPage({super.key, required this.userId});

  @override
  State<ShowUserPage> createState() => _ShowUserPageState();
}

class _ShowUserPageState extends State<ShowUserPage> {
  late Future<User> _futureUser;
  bool _wasUpdated = false;

  @override
  void initState() {
    super.initState();
    _futureUser = fetchUser();
  }

  Future<User> fetchUser() async {
    final apiUrl = dotenv.env['API_URL'];
    if (apiUrl == null || apiUrl.isEmpty) {
      throw Exception('API_URL não definido');
    }

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    if (token == null) throw Exception('Token não encontrado');

    final url = Uri.parse('$apiUrl/users/${widget.userId}');

    final response = await http.get(
      url,
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      // Dependendo da sua API, o usuário pode estar diretamente no JSON ou dentro de 'data'
      // Exemplo para caso venha dentro de 'data':
      // final userJson = json['data'];
      // return User.fromJson(userJson);
      final updatedUser = User.fromJson(json);
      return updatedUser;
    } else {
      throw Exception('Erro ao carregar usuário: ${response.statusCode}');
    }
  }

  void _showDeleteConfirmation(BuildContext context, int userId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmar eliminação'),
        content: const Text('Tem certeza que deseja eliminar este utilizador?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.of(ctx).pop(); // Fecha o diálogo
              _deleteUser(userId); // Chama o delete
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteUser(int userId) async {
    final apiUrl = dotenv.env['API_URL'];
    if (apiUrl == null || apiUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('API_URL não está definido no .env')),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    final url = Uri.parse('$apiUrl/users/$userId');
    final response = await http.delete(
      url,
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    if (!mounted) return;
    if (response.statusCode == 200 || response.statusCode == 204) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Utilizador eliminado com sucesso!')),
      );
      Navigator.pop(context, true); // Volta com sinal de que houve mudança
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao eliminar utilizador: ${response.statusCode}'),
        ),
      );
    }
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
          title: const Text('Details User'),
          actions: [if (user != null) MyCascadingMenu(user.role)],
        ),
        body: FutureBuilder<User>(
          future: _futureUser,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text('Erro: ${snapshot.error}'));
            } else if (!snapshot.hasData) {
              return const Center(child: Text('User not found.'));
            }

            final user = snapshot.data!;

            return Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (user.photo?.isNotEmpty ?? false)
                      Center(
                        child: ClipOval(
                          child: NetworkImageFromApi(
                            imageUrl: user.photo!,
                            width: 150,
                            height: 150,
                            fit: BoxFit.cover,
                          ),
                        ),
                      )
                    else
                      Center(child: Icon(Icons.person, size: 150)),
                    Text(
                      user.name,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Email:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    Text(user.email, style: TextStyle(color: textColor)),
                    const SizedBox(height: 12),
                    Text(
                      'Função:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    Text(user.role, style: TextStyle(color: textColor)),
                  ],
                ),
              ),
              bottomNavigationBar: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 24,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Theme.of(context).colorScheme.surface.withAlpha(0),
                      Theme.of(context).colorScheme.surface.withAlpha(230),
                    ],
                  ),
                ),

                child: SafeArea(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () =>
                            _showDeleteConfirmation(context, widget.userId),
                        icon: const Icon(Icons.delete),
                        label: const Text('Delete User'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => EditUserPage(userId: user.id),
                            ),
                          );

                          if (result == true) {
                            _wasUpdated = true;

                            setState(() {
                              _futureUser = fetchUser();
                            });
                          }
                        },
                        icon: const Icon(Icons.edit),
                        label: const Text('Editar'),
                      ),

                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CameraButton(
                                uploadEndpoint:
                                    'http://10.0.2.2:8001/api/users/${user.id}/photo',
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.camera_alt),
                        label: const Text('Câmara'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
