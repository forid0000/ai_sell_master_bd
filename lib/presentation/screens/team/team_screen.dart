import 'package:flutter/material.dart';

class TeamScreen extends StatelessWidget {
  const TeamScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Team Management')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildTeamMemberTile('Rahim Ahmed', 'Owner', Colors.purple),
          _buildTeamMemberTile('Karim Ullah', 'Manager', Colors.blue),
          _buildTeamMemberTile('Sumi Akter', 'Salesman', Colors.green),
          _buildTeamMemberTile('Abul Kashem', 'Warehouse', Colors.orange),
          const SizedBox(height: 24),
          const Text('Permissions Overview', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          _buildPermissionToggle('Can edit inventory'),
          _buildPermissionToggle('Can view profit/loss'),
          _buildPermissionToggle('Can delete orders'),
          _buildPermissionToggle('Can access AI Coach'),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(onPressed: () {}, label: const Text('Add Member'), icon: const Icon(Icons.person_add)),
    );
  }

  Widget _buildTeamMemberTile(String name, String role, Color color) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(backgroundColor: color.withValues(alpha: 0.1), child: Text(name[0], style: TextStyle(color: color, fontWeight: FontWeight.bold))),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(role),
        trailing: const Icon(Icons.more_vert),
      ),
    );
  }

  Widget _buildPermissionToggle(String label) {
    return SwitchListTile(
      value: true,
      onChanged: (v) {},
      title: Text(label, style: const TextStyle(fontSize: 14)),
      dense: true,
    );
  }
}
