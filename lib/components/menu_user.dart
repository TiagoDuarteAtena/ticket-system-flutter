import 'package:flutter/material.dart';
import 'package:ticket_system/pages/auths/register.dart';
import 'package:ticket_system/pages/home.dart';
import 'package:ticket_system/pages/tickets/create_ticket.dart';
import 'package:ticket_system/pages/tickets/tickets.dart';
import 'package:ticket_system/pages/users/users.dart';
import 'package:ticket_system/utils/auth_service.dart';

class MyCascadingMenu extends StatefulWidget {
  final String role;
  /*   final String name; */

  const MyCascadingMenu(this.role /* this.name,  */, {super.key});

  @override
  State<MyCascadingMenu> createState() => _MyCascadingMenuState();
}

class _MyCascadingMenuState extends State<MyCascadingMenu> {
  final FocusNode _buttonFocusNode = FocusNode(debugLabel: 'Menu Button');

  @override
  void dispose() {
    _buttonFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MenuAnchor(
      childFocusNode: _buttonFocusNode,
      menuChildren: <Widget>[
        // Apenas para admins
        if (widget.role == 'admin') ...[
          MenuItemButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const UsersPage()),
              );
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.people),
                SizedBox(width: 8),
                Text('Users'),
              ],
            ),
          ),
          MenuItemButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const TicketsPage()),
              );
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.confirmation_number),
                SizedBox(width: 8),
                Text('Tickets'),
              ],
            ),
          ),
          MenuItemButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const RegisterUserPage(),
                ),
              );
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.person_add),
                SizedBox(width: 8),
                Text('Register User'),
              ],
            ),
          ),
        ],
        MenuItemButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const CreateTicketPage()),
            );
          },
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.edit_document),
              SizedBox(width: 8),
              Text('Create Ticket'),
            ],
          ),
        ),
        // Para todos
        MenuItemButton(
          onPressed: () {
            AuthService.logout();
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const HomePage()),
              (route) => false,
            );
          },
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.logout),
              SizedBox(width: 8),
              Text('Logout'),
            ],
          ),
        ),
      ],
      builder: (_, MenuController controller, Widget? child) {
        return IconButton(
          focusNode: _buttonFocusNode,
          onPressed: () {
            if (controller.isOpen) {
              controller.close();
            } else {
              controller.open();
            }
          },
          icon: const Icon(Icons.more_vert),
        );
      },
    );
  }
}
