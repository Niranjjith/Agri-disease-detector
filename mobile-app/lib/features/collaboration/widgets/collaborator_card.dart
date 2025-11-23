import 'package:flutter/material.dart';

class CollaboratorCard extends StatelessWidget {
  final Map<String, dynamic> collaborator;
  final VoidCallback onTap;

  const CollaboratorCard({
    super.key,
    required this.collaborator,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primary,
          child: Text(
            (collaborator['name'] ?? 'U')[0].toUpperCase(),
            style: const TextStyle(color: Colors.white),
          ),
        ),
        title: Text(collaborator['name'] ?? 'Unknown'),
        subtitle: Text(collaborator['role'] ?? 'Collaborator'),
        trailing: IconButton(
          icon: const Icon(Icons.more_vert),
          onPressed: onTap,
        ),
        onTap: onTap,
      ),
    );
  }
}

